import 'package:bta3_physia_admin/features/lessons/data/models/lesson_exam_model.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/lesson_exam_cubit.dart';

class LessonsScreenArgs {
  const LessonsScreenArgs({required this.courseId, required this.courseTitle});

  final String courseId;
  final String courseTitle;
}

class LessonExamSettingsArgs {
  const LessonExamSettingsArgs({
    required this.courseId,
    this.exam,
    this.lessonId,
    this.lessonTitle = '',
  });

  final String courseId;
  final LessonExamModel? exam;
  final String? lessonId;
  final String lessonTitle;
}

class LessonExamResult {
  const LessonExamResult({this.exam, this.didChange = true});

  final LessonExamModel? exam;
  final bool didChange;
}

class LessonQuestionFormArgs {
  const LessonQuestionFormArgs({required this.cubit, this.questionId});

  final LessonExamCubit cubit;
  final String? questionId;
}
