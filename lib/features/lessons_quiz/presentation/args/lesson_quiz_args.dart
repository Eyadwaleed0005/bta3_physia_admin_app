import 'package:bta3_physia_admin/features/lessons_quiz/data/models/lesson_quiz_model.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/lesson_quiz_cubit.dart';

class LessonQuizSettingsArgs {
  const LessonQuizSettingsArgs({
    required this.courseId,
    this.exam,
    this.lessonId,
    this.lessonTitle = '',
  });

  final String courseId;
  final LessonQuizModel? exam;
  final String? lessonId;
  final String lessonTitle;
}

class LessonQuizResult {
  const LessonQuizResult({this.exam, this.didChange = true});

  final LessonQuizModel? exam;
  final bool didChange;
}

class LessonQuizQuestionFormArgs {
  const LessonQuizQuestionFormArgs({required this.cubit, this.questionId});

  final LessonQuizCubit cubit;
  final String? questionId;
}
