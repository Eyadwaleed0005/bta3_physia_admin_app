import 'package:bta3_physia_admin/features/exams/data/models/exam_draft.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_model.dart';
import 'package:equatable/equatable.dart';

enum ExamQuestionsStatus { loading, ready, failure }

enum ExamSaveOutcome { saved, invalidPublish, editBlocked, failure }

class ExamQuestionsState extends Equatable {
  const ExamQuestionsState({
    this.status = ExamQuestionsStatus.ready,
    this.examId,
    this.originalExam,
    this.draft = const ExamDraft(),
    this.isCreating = true,
    this.isSaving = false,
    this.errorMessage,
  });

  final ExamQuestionsStatus status;
  final String? examId;
  final ExamModel? originalExam;
  final ExamDraft draft;
  final bool isCreating;
  final bool isSaving;
  final String? errorMessage;

  bool get isEditing => originalExam != null;

  bool get isPublished => draft.status == ExamStatus.published;

  bool get hasQuestions => draft.hasQuestions;

  int get questionsCount => draft.questionsCount;

  int get totalScore => draft.totalScore;

  ExamQuestionModel? questionById(String questionId) {
    return draft.questionById(questionId);
  }

  ExamQuestionsState copyWith({
    ExamQuestionsStatus? status,
    String? examId,
    ExamModel? originalExam,
    ExamDraft? draft,
    bool? isCreating,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ExamQuestionsState(
      status: status ?? this.status,
      examId: examId ?? this.examId,
      originalExam: originalExam ?? this.originalExam,
      draft: draft ?? this.draft,
      isCreating: isCreating ?? this.isCreating,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    examId,
    originalExam,
    draft,
    isCreating,
    isSaving,
    errorMessage,
  ];
}
