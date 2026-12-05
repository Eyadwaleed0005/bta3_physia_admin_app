import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/dummy_live_data.dart';
import '../../data/models/live_stream_model.dart';
import 'live_state.dart';

class LiveCubit extends Cubit<LiveState> {
  final GetActiveGradesUseCase _getActiveGradesUseCase;

  bool _isLoadingGrades = false;

  LiveCubit({required GetActiveGradesUseCase getActiveGradesUseCase})
    : _getActiveGradesUseCase = getActiveGradesUseCase,
      super(const LiveState());

  Future<void> loadGrades() async {
    if (isClosed || _isLoadingGrades) return;

    _isLoadingGrades = true;

    emit(state.copyWith(isGradesLoading: true));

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
        (List<GradeEntity> grades) =>
            emit(state.copyWith(isGradesLoading: false, grades: grades)),
      );
    } finally {
      _isLoadingGrades = false;
    }
  }

  Future<void> load() async {
    if (isClosed) return;

    emit(state.copyWith(status: LiveStatus.loading, clearError: true));

    final Either<AppErrorModel, LiveStreamModel?> result =
        await DummyLiveData.load();

    if (isClosed) return;

    result.fold(
      (AppErrorModel error) => emit(
        state.copyWith(status: LiveStatus.failure, errorMessage: error.message),
      ),
      (LiveStreamModel? live) => emit(
        live == null
            ? state.copyWith(
                status: LiveStatus.empty,
                clearLive: true,
                clearError: true,
              )
            : state.copyWith(
                status: LiveStatus.current,
                live: live,
                clearError: true,
              ),
      ),
    );
  }

  Future<void> retry() => load();

  void saveLive(LiveStreamModel live) {
    if (isClosed) return;

    DummyLiveData.save(live);

    emit(
      state.copyWith(status: LiveStatus.current, live: live, clearError: true),
    );
  }

  void endLive() {
    if (isClosed) return;

    DummyLiveData.end();

    emit(
      state.copyWith(
        status: LiveStatus.empty,
        clearLive: true,
        clearError: true,
      ),
    );
  }
}
