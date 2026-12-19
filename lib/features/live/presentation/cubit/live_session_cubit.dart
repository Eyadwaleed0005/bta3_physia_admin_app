import 'package:bta3_physia_admin/core/connection/cubit/network_status_cubit.dart';
import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:bta3_physia_admin/features/live/domain/entities/live_session_entity.dart';
import 'package:bta3_physia_admin/features/live/domain/entities/meeting_type.dart';
import 'package:bta3_physia_admin/features/live/domain/use_case/delete_live_session_use_case.dart';
import 'package:bta3_physia_admin/features/live/domain/use_case/get_live_session_use_case.dart';
import 'package:bta3_physia_admin/features/live/domain/use_case/save_live_session_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'live_session_state.dart';

class LiveSessionCubit extends Cubit<LiveSessionState> {
  final GetActiveGradesUseCase _getActiveGradesUseCase;
  final GetLiveSessionUseCase _getLiveSessionUseCase;
  final SaveLiveSessionUseCase _saveLiveSessionUseCase;
  final DeleteLiveSessionUseCase _deleteLiveSessionUseCase;
  final NetworkStatusCubit _networkStatusCubit;

  LiveSessionCubit({
    required GetActiveGradesUseCase getActiveGradesUseCase,
    required GetLiveSessionUseCase getLiveSessionUseCase,
    required SaveLiveSessionUseCase saveLiveSessionUseCase,
    required DeleteLiveSessionUseCase deleteLiveSessionUseCase,
    required NetworkStatusCubit networkStatusCubit,
  }) : _getActiveGradesUseCase = getActiveGradesUseCase,
       _getLiveSessionUseCase = getLiveSessionUseCase,
       _saveLiveSessionUseCase = saveLiveSessionUseCase,
       _deleteLiveSessionUseCase = deleteLiveSessionUseCase,
       _networkStatusCubit = networkStatusCubit,
       super(const LiveSessionState());

  bool _isLoadingGrades = false;
  bool _isInitialized = false;
  bool _isFetchingLiveSession = false;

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
    await loadLiveSession();
  }

  Future<void> loadLiveSession() {
    return _loadLiveSession(showInitialLoading: true, forceNetworkCheck: false);
  }

  Future<void> refreshLiveSession() {
    return _loadLiveSession(showInitialLoading: false, forceNetworkCheck: true);
  }

  Future<void> _loadLiveSession({
    required bool showInitialLoading,
    required bool forceNetworkCheck,
  }) async {
    if (_isFetchingLiveSession || state.isSaving || state.isDeleting) {
      return;
    }

    if (isClosed) {
      return;
    }

    _isFetchingLiveSession = true;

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

      final result = await _getLiveSessionUseCase();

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
        (liveSession) {
          if (liveSession == null) {
            emit(
              state.copyWith(
                status: LiveSessionStatus.empty,
                clearLiveSession: true,
                clearError: true,
              ),
            );

            return;
          }

          emit(
            state.copyWith(
              status: LiveSessionStatus.loaded,
              liveSession: liveSession,
              clearError: true,
            ),
          );
        },
      );
    } finally {
      _isFetchingLiveSession = false;
    }
  }

  Future<bool> saveLiveSession({
    required String title,
    required String gradeId,
    required MeetingType meetingType,
    required String meetingUrl,
  }) async {
    if (_isFetchingLiveSession || state.isSaving || state.isDeleting) {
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
        emit(
          state.copyWith(
            status: LiveSessionStatus.loaded,
            liveSession: liveSession,
            clearError: true,
          ),
        );
        return true;
      },
    );
  }

  Future<void> deleteLiveSession() async {
    final liveSession = state.liveSession;
    if (liveSession == null ||
        state.isDeleting ||
        state.isSaving ||
        _isFetchingLiveSession) {
      return;
    }
    emit(state.copyWith(status: LiveSessionStatus.deleting, clearError: true));
    final result = await _deleteLiveSessionUseCase(
      gradeId: liveSession.gradeId,
    );

    if (isClosed) {
      return;
    }

    result.fold(
      (errorModel) {
        emit(
          state.copyWith(
            status: LiveSessionStatus.failure,
            liveSession: liveSession,
            errorModel: errorModel,
          ),
        );
      },
      (_) {
        emit(
          state.copyWith(
            status: LiveSessionStatus.deleteSuccess,
            clearLiveSession: true,
            clearError: true,
          ),
        );
      },
    );
  }

  void clearError() {
    if (state.errorModel == null) {
      return;
    }
    emit(state.copyWith(clearError: true));
  }
}
