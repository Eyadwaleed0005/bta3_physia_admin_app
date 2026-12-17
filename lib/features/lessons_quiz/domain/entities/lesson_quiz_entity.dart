import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_entity.dart';

class LessonQuizEntity {
  const LessonQuizEntity({required this.lessonId, required this.questions});

  final String lessonId;
  final List<LessonQuizQuestionEntity> questions;

  bool get hasQuestions {
    return questions.isNotEmpty;
  }

  int get questionsCount {
    return questions.length;
  }

  int get totalDegrees {
    return questions.fold<int>(0, (total, question) => total + question.degree);
  }

  bool get hasQuestionsWithoutCorrectAnswer {
    return questions.any((question) => !question.hasCorrectChoice);
  }

  bool get allQuestionsHaveCorrectAnswers {
    return questions.isNotEmpty &&
        questions.every((question) => question.hasCorrectChoice);
  }

  LessonQuizEntity copyWith({
    String? lessonId,
    List<LessonQuizQuestionEntity>? questions,
  }) {
    return LessonQuizEntity(
      lessonId: lessonId ?? this.lessonId,
      questions: questions ?? this.questions,
    );
  }

  factory LessonQuizEntity.empty({required String lessonId}) {
    return LessonQuizEntity(lessonId: lessonId, questions: const []);
  }
}
