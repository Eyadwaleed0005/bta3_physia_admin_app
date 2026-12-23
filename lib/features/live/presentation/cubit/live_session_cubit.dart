import 'package:bta3_physia_admin/core/connection/cubit/network_status_cubit.dart';
import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:bta3_physia_admin/features/live/domain/entities/live_session_entity.dart';
import 'package:bta3_physia_admin/features/live/domain/entities/meeting_type.dart';
import 'package:bta3_physia_admin/features/live/domain/use_case/delete_live_session_use_case.dart';
import 'package:bta3_physia_admin/features/live/domain/use_case/get_live_sessions_use_case.dart';
import 'package:bta3_physia_admin/features/live/domain/use_case/save_live_session_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'live_session_state.dart';

class LiveSessionCubit extends Cubit<LiveSessionState> {
  final GetActiveGradesUseCase _getActiveGradesUseCase;
  final GetLiveSessionsUseCase _getLiveSessionsUseCase;
  final SaveLiveSessionUseCase _saveLiveSessionUseCase;
  final DeleteLiveSessionUseCase _deleteLiveSessionUseCase;
  final NetworkStatusCubit _networkStatusCubit;

  LiveSessionCubit({
    required GetActiveGradesUseCase getActiveGradesUseCase,
    required GetLiveSessionsUseCase getLiveSessionsUseCase,
    required SaveLiveSessionUseCase saveLiveSessionUseCase,
    required DeleteLiveSessionUseCase deleteLiveSessionUseCase,
    required NetworkStatusCubit networkStatusCubit,
  }) : _getActiveGradesUseCase = getActiveGradesUseCase,
       _getLiveSessionsUseCase = getLiveSessionsUseCase,
       _saveLiveSessionUseCase = saveLiveSessionUseCase,
       _deleteLiveSessionUseCase = deleteLiveSessionUseCase,
       _networkStatusCubit = networkStatusCubit,
       super(const LiveSessionState());

  bool _isLoadingGrades = false;
  bool _isInitialized = false;
  bool _isFetchingLiveSessions = false;

  Future<void> loadGrades() async {
    if (isClosed || _isLoadingGrades) return;

    _isLoadingGrades = true;

    emit(state.copyWith(isGradesLoading: true, clearGradesError: true));

    try {
      final Either<AppErrorModel, List<GradeEntity>> result =
          await _getActiveGradesUseCase();

      if (isClosed) return;

      result.fold(
        (AppErrorModel error) => emit(
          state.copyWith(
            isGradesLoading: false,
            gradesErrorMessage: error.message,
          ),
        ),
        (List<GradeEntity> grades) => emit(
          state.copyWith(
            isGradesLoading: false,
            grades: grades,
            clearGradesError: true,
          ),
        ),
      );
    } finally {
      _isLoadingGrades = false;
    }
  }

  Future<void> initialize() async {
    if (_isInitialized || isClosed) {
      return;
    }

    _isInitialized = true;

    await loadGrades();
    await loadLiveSessions();
  }

  Future<void> loadLiveSessions() {
    return _loadLiveSessions(showInitialLoading: true, forceNetworkCheck: false);
  }

  Future<void> refreshLiveSessions() {
    return _loadLiveSessions(showInitialLoading: false, forceNetworkCheck: true);
  }

  Future<void> _loadLiveSessions({
    required bool showInitialLoading,
    required bool forceNetworkCheck,
  }) async {
    if (_isFetchingLiveSessions || state.isSaving || state.isDeleting) {
      return;
    }

    if (isClosed) {
      return;
    }

    _isFetchingLiveSessions = true;

    try {
      if (forceNetworkCheck) {
        try {
          await _networkStatusCubit.checkConnection(
            forceShowOfflineBanner: true,
          );
        } catch (_) {}
      }

      if (isClosed) {
        return;
      }

      final bool isRetrying =
          state.livesessionStatus == LiveSessionStatus.failure;

      // A retry from the failure screen must show loading feedback and must be
      // able to emit a new failure; otherwise the button appears to do nothing.
      final bool shouldShowLoading =
          isRetrying ||
          (showInitialLoading &&
              state.livesessionStatus == LiveSessionStatus.initial);

      if (shouldShowLoading) {
        emit(
          state.copyWith(status: LiveSessionStatus.loading, clearError: true),
        );
      }

      final result = await _getLiveSessionsUseCase();

      if (isClosed) {
        return;
      }

      result.fold(
        (errorModel) => emit(
          state.copyWith(
            status: LiveSessionStatus.failure,
            errorModel: errorModel,
          ),
        ),
        (List<LiveSessionEntity> liveSessions) => emit(
          state.copyWith(
            status: liveSessions.isEmpty
                ? LiveSessionStatus.empty
                : LiveSessionStatus.loaded,
            liveSessions: List<LiveSessionEntity>.unmodifiable(
              _sortedLives(liveSessions),
            ),
            clearDeletingGrade: true,
            clearError: true,
          ),
        ),
      );
    } finally {
      _isFetchingLiveSessions = false;
    }
  }

  Future<bool> saveLiveSession({
    required String title,
    required String gradeId,
    required MeetingType meetingType,
    required String meetingUrl,
  }) async {
    if (_isFetchingLiveSessions || state.isSaving || state.isDeleting) {
      return false;
    }

    final String normalizedTitle = title.trim();
    final String normalizedGradeId = gradeId.trim();
    final String normalizedUrl = meetingUrl.trim();

    if (normalizedTitle.isEmpty ||
        normalizedGradeId.isEmpty ||
        !meetingType.matchesUrl(normalizedUrl)) {
      return false;
    }

    if (state.hasLiveForGrade(normalizedGradeId)) {
      return false;
    }

    final liveSession = LiveSessionEntity(
      title: normalizedTitle,
      gradeId: normalizedGradeId,
      platformType: meetingType,
      meetingUrl: normalizedUrl,
    );

    emit(state.copyWith(status: LiveSessionStatus.saving, clearError: true));

    final result = await _saveLiveSessionUseCase(liveSession: liveSession);

    if (isClosed) {
      return false;
    }

    return result.fold(
      (errorModel) {
        emit(
          state.copyWith(
            status: LiveSessionStatus.failure,
            errorModel: errorModel,
          ),
        );
        return false;
      },
      (_) {
        final List<LiveSessionEntity> updated = <LiveSessionEntity>[
          ...state.liveSessions.where(
            (LiveSessionEntity live) => live.gradeId.trim() != normalizedGradeId,
          ),
          liveSession,
        ];

        emit(
          state.copyWith(
            status: LiveSessionStatus.loaded,
            liveSessions: List<LiveSessionEntity>.unmodifiable(
              _sortedLives(updated),
            ),
            clearError: true,
          ),
        );
        return true;
      },
    );
  }

  Future<bool> deleteLiveSession({required String gradeId}) async {
    final String normalizedGradeId = gradeId.trim();

    if (normalizedGradeId.isEmpty ||
        state.isDeleting ||
        state.isSaving ||
        _isFetchingLiveSessions) {
      return false;
    }

    if (state.liveForGrade(normalizedGradeId) == null) {
      return false;
    }

    emit(
      state.copyWith(
        status: LiveSessionStatus.deleting,
        deletingGradeId: normalizedGradeId,
        clearError: true,
      ),
    );

    final result = await _deleteLiveSessionUseCase(gradeId: normalizedGradeId);

    if (isClosed) {
      return false;
    }

    return result.fold(
      (errorModel) {
        emit(
          state.copyWith(
            status: LiveSessionStatus.failure,
            clearDeletingGrade: true,
            errorModel: errorModel,
          ),
        );
        return false;
      },
      (_) {
        final List<LiveSessionEntity> remaining = state.liveSessions
            .where(
              (LiveSessionEntity live) =>
                  live.gradeId.trim() != normalizedGradeId,
            )
            .toList(growable: false);

        emit(
          state.copyWith(
            status: LiveSessionStatus.deleteSuccess,
            liveSessions: List<LiveSessionEntity>.unmodifiable(remaining),
            clearDeletingGrade: true,
            clearError: true,
          ),
        );
        return true;
      },
    );
  }

  void clearError() {
    if (state.errorModel == null) {
      return;
    }
    emit(state.copyWith(clearError: true));
  }

  List<LiveSessionEntity> _sortedLives(List<LiveSessionEntity> liveSessions) {
    final Map<String, int> orderByGradeId = <String, int>{
      for (final GradeEntity grade in state.grades)
        grade.gradeId: grade.displayOrder,
    };

    final List<LiveSessionEntity> sorted = List<LiveSessionEntity>.of(
      liveSessions,
    );

    sorted.sort((LiveSessionEntity first, LiveSessionEntity second) {
      final int firstOrder = orderByGradeId[first.gradeId] ?? 1 << 30;
      final int secondOrder = orderByGradeId[second.gradeId] ?? 1 << 30;

      if (firstOrder != secondOrder) {
        return firstOrder.compareTo(secondOrder);
      }

      return first.gradeId.compareTo(second.gradeId);
    });

    return sorted;
  }
}
