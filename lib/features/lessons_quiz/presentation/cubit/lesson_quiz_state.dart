import 'package:bta3_physia_admin/features/lessons_quiz/data/models/lesson_quiz_model.dart';
import 'package:equatable/equatable.dart';

enum LessonQuizSaveOutcome { saved, deleted, invalid, failure }

class LessonQuizState extends Equatable {
  const LessonQuizState({
    required this.exam,
    this.courseId,
    this.lessonId,
    this.lessonTitle = '',
    this.isSaving = false,
    this.errorMessage,
  });

  final LessonQuizModel exam;
  final String? courseId;
  final String? lessonId;
  final String lessonTitle;
  final bool isSaving;
  final String? errorMessage;

  bool get isDraftMode => lessonId == null;

  bool get hasQuestions => exam.questions.isNotEmpty;

  int get questionsCount => exam.questionsCount;

  LessonQuizQuestionModel? questionById(String questionId) {
    return exam.questionById(questionId);
  }

  LessonQuizState copyWith({
    LessonQuizModel? exam,
    String? courseId,
    String? lessonId,
    String? lessonTitle,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LessonQuizState(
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
