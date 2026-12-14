import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_entity.dart';

class LessonQuizQuestionsArgs {
  const LessonQuizQuestionsArgs({required this.lessonId});

  final String lessonId;
}

class LessonQuizQuestionCreateArgs {
  const LessonQuizQuestionCreateArgs({required this.lessonId});

  final String lessonId;
}

class LessonQuizQuestionEditArgs {
  const LessonQuizQuestionEditArgs({required this.question});

  final LessonQuizQuestionEntity question;
}