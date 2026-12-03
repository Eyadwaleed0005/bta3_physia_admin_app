import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/exams/data/models/dummy_exams_data.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_attempt_model.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_model.dart';
import 'package:bta3_physia_admin/features/students/data/models/dummy_students_data.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'exam_manage_state.dart';

class ExamManageCubit extends Cubit<ExamManageState> {
  ExamManageCubit() : super(const ExamManageState());

  int _requestId = 0;

  Future<void> load(String examId) async {
    if (isClosed) return;

    final int requestId = ++_requestId;

    emit(const ExamManageState(status: ExamViewStatus.loading));

    final Either<AppErrorModel, ExamModel> result =
        await DummyExamsData.loadExam(examId);

    if (isClosed || requestId != _requestId) return;

    result.fold(
      (AppErrorModel error) => emit(
        ExamManageState(
          status: ExamViewStatus.failure,
          errorMessage: error.message,
        ),
      ),
      (ExamModel exam) => emit(
        ExamManageState(
          status: ExamViewStatus.success,
          exam: exam,
          attempts: DummyExamsData.attemptsOf(exam.id),
        ),
      ),
    );
  }

  Future<void> retry() async {
    final String? examId = state.exam?.id;

    if (isClosed || examId == null) return;

    await load(examId);
  }

  Future<void> refresh() async {
    final String? examId = state.exam?.id;

    if (isClosed || examId == null) return;

    final int requestId = ++_requestId;

    final Either<AppErrorModel, ExamModel> result =
        await DummyExamsData.loadExam(examId);

    if (isClosed || requestId != _requestId) return;

    result.fold(
      (AppErrorModel error) =>
          emit(state.copyWith(errorMessage: error.message)),
      (ExamModel exam) => emit(
        state.copyWith(
          status: ExamViewStatus.success,
          exam: exam,
          attempts: DummyExamsData.attemptsOf(exam.id),
          clearError: true,
        ),
      ),
    );
  }

  /// Reloads the profile snapshot used by the attempt-details screen. Called
  /// after returning from the student settings screen so account-status (or
  /// other profile) changes appear immediately. If the student was deleted,
  /// the snapshot is cleared. Emits only when the profile actually changed.
  void refreshAttemptStudent(String studentId) {
    if (isClosed) return;

    final StudentModel? student = DummyStudentsData.findById(studentId);

    emit(
      state.copyWith(
        attemptStudent: student,
        clearAttemptStudent: student == null,
      ),
    );
  }

  Future<ExamPublishOutcome> setPublished(bool published) async {
    if (isClosed || state.isBusy) return ExamPublishOutcome.failure;

    final ExamModel? exam = state.exam;

    if (exam == null) return ExamPublishOutcome.failure;

    if (published && !exam.canPublish) {
      return ExamPublishOutcome.invalidContent;
    }

    emit(state.copyWith(isBusy: true, clearError: true));

    final Either<AppErrorModel, ExamModel> result =
        await DummyExamsData.setStatus(
          exam.id,
          published ? ExamStatus.published : ExamStatus.unpublished,
        );

    if (isClosed) return ExamPublishOutcome.failure;

    return result.fold(
      (AppErrorModel error) {
        emit(state.copyWith(isBusy: false, errorMessage: error.message));
        return ExamPublishOutcome.failure;
      },
      (ExamModel updated) {
        emit(state.copyWith(exam: updated, isBusy: false, clearError: true));
        return ExamPublishOutcome.updated;
      },
    );
  }

  Future<ExamDeleteOutcome> deleteExam() async {
    if (isClosed || state.isBusy) return ExamDeleteOutcome.failure;

    final ExamModel? exam = state.exam;

    if (exam == null) return ExamDeleteOutcome.failure;

    if (!state.canDelete) return ExamDeleteOutcome.blockedByRunningAttempt;

    emit(state.copyWith(isBusy: true, clearError: true));

    final Either<AppErrorModel, Unit> result = await DummyExamsData.deleteExam(
      exam.id,
    );

    if (isClosed) return ExamDeleteOutcome.failure;

    return result.fold(
      (AppErrorModel error) {
        emit(state.copyWith(isBusy: false, errorMessage: error.message));

        return error.code == 'exam_delete_blocked'
            ? ExamDeleteOutcome.blockedByRunningAttempt
            : ExamDeleteOutcome.failure;
      },
      (_) {
        emit(
          state.copyWith(
            exam: null,
            attempts: const <ExamAttemptModel>[],
            isBusy: false,
            clearError: true,
          ),
        );
        return ExamDeleteOutcome.deleted;
      },
    );
  }

  @override
  Future<void> close() {
    _requestId++;
    return super.close();
  }
}
