import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/exams/data/models/dummy_exams_data.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'exams_state.dart';

class ExamsCubit extends Cubit<ExamsState> {
  ExamsCubit() : super(const ExamsState());

  int _requestId = 0;

  Future<void> load() async {
    if (isClosed) return;

    final int requestId = ++_requestId;

    emit(state.copyWith(status: ExamsStatus.loading, clearError: true));

    await _fetch(requestId);
  }

  Future<void> retry() async {
    if (isClosed) return;

    final int requestId = ++_requestId;

    emit(state.copyWith(status: ExamsStatus.loading, clearError: true));

    await _fetch(requestId);
  }

  /// Reloads without blanking the current content.
  Future<void> refresh() async {
    if (isClosed) return;

    final int requestId = ++_requestId;

    await _fetch(requestId);
  }

  Future<void> _fetch(int requestId) async {
    final Either<AppErrorModel, List<ExamModel>> result =
        await DummyExamsData.load();

    if (isClosed || requestId != _requestId) return;

    result.fold(
      (AppErrorModel error) => emit(
        state.copyWith(
          status: ExamsStatus.failure,
          errorMessage: error.message,
        ),
      ),
      (List<ExamModel> exams) => emit(
        state.copyWith(
          status: exams.isEmpty ? ExamsStatus.empty : ExamsStatus.success,
          exams: exams,
          clearError: true,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _requestId++;
    return super.close();
  }
}
