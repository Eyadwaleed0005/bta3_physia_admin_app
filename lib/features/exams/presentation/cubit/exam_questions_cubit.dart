import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/exams/data/models/dummy_exams_data.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_draft.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'exam_questions_state.dart';

class ExamQuestionsCubit extends Cubit<ExamQuestionsState> {
  ExamQuestionsCubit() : super(const ExamQuestionsState());

  int _requestId = 0;

  void beginCreate() {
    if (isClosed) return;

    _requestId++;
    emit(const ExamQuestionsState());
  }

  Future<void> beginEdit(String examId) async {
    if (isClosed) return;

    final int requestId = ++_requestId;

    emit(
      ExamQuestionsState(
        status: ExamQuestionsStatus.loading,
        examId: examId,
        isCreating: false,
      ),
    );

    final Either<AppErrorModel, ExamModel> result =
        await DummyExamsData.loadExam(examId);

    if (isClosed || requestId != _requestId) return;

    result.fold(
      (AppErrorModel error) => emit(
        state.copyWith(
          status: ExamQuestionsStatus.failure,
          errorMessage: error.message,
        ),
      ),
      (ExamModel exam) => emit(
        ExamQuestionsState(
          status: ExamQuestionsStatus.ready,
          examId: exam.id,
          originalExam: exam,
          draft: ExamDraft.fromExam(exam),
          isCreating: false,
        ),
      ),
    );
  }

  void updateDraft(ExamDraft draft) {
    if (isClosed) return;

    emit(state.copyWith(draft: draft, clearError: true));
  }

  void upsertQuestion(ExamQuestionModel question) {
    if (isClosed) return;

    updateDraft(state.draft.upsertQuestion(question));
  }

  void deleteQuestion(String questionId) {
    if (isClosed) return;

    updateDraft(state.draft.removeQuestion(questionId));
  }

  Future<ExamSaveOutcome> save({required bool? publish}) async {
    if (isClosed || state.isSaving) return ExamSaveOutcome.failure;

    final ExamDraft draft = state.draft;

    if (publish == true && !draft.canPublish) {
      return ExamSaveOutcome.invalidPublish;
    }

    final ExamModel? existing = state.originalExam;

    if (existing != null && DummyExamsData.hasAnyAttempt(existing.id)) {
      return ExamSaveOutcome.editBlocked;
    }

    final ExamStatus targetStatus = publish == null
        ? (existing?.status ?? ExamStatus.unpublished)
        : (publish ? ExamStatus.published : ExamStatus.unpublished);

    emit(state.copyWith(isSaving: true, clearError: true));

    final ExamModel exam = existing == null
        ? draft.toNewExam(id: DummyExamsData.newExamId(), status: targetStatus)
        : draft.applyTo(existing, status: targetStatus);

    final Either<AppErrorModel, ExamModel> result =
        await DummyExamsData.saveExam(exam);

    if (isClosed) return ExamSaveOutcome.failure;

    return result.fold(
      (AppErrorModel error) {
        emit(state.copyWith(isSaving: false, errorMessage: error.message));
        return ExamSaveOutcome.failure;
      },
      (ExamModel saved) {
        emit(
          state.copyWith(
            status: ExamQuestionsStatus.ready,
            examId: saved.id,
            originalExam: saved,
            draft: ExamDraft.fromExam(saved),
            isCreating: false,
            isSaving: false,
            clearError: true,
          ),
        );
        return ExamSaveOutcome.saved;
      },
    );
  }

  @override
  Future<void> close() {
    _requestId++;
    return super.close();
  }
}
