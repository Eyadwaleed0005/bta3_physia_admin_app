import 'package:bta3_physia_admin/features/lessons/data/models/lesson_exam_model.dart';
import 'package:equatable/equatable.dart';

enum LessonExamSaveOutcome { saved, deleted, invalid, failure }

class LessonExamState extends Equatable {
  const LessonExamState({
    required this.exam,
    this.courseId,
    this.lessonId,
    this.lessonTitle = '',
    this.isSaving = false,
    this.errorMessage,
  });

  final LessonExamModel exam;
  final String? courseId;
  final String? lessonId;
  final String lessonTitle;
  final bool isSaving;
  final String? errorMessage;

  bool get isDraftMode => lessonId == null;

  bool get hasQuestions => exam.questions.isNotEmpty;

  int get questionsCount => exam.questionsCount;

  LessonQuestionModel? questionById(String questionId) {
    return exam.questionById(questionId);
  }

  LessonExamState copyWith({
    LessonExamModel? exam,
    String? courseId,
    String? lessonId,
    String? lessonTitle,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LessonExamState(
      exam: exam ?? this.exam,
      courseId: courseId ?? this.courseId,
      lessonId: lessonId ?? this.lessonId,
      lessonTitle: lessonTitle ?? this.lessonTitle,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    exam,
    courseId,
    lessonId,
    lessonTitle,
    isSaving,
    errorMessage,
  ];
}
