import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_entity.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_image_file.dart';
import 'package:dartz/dartz.dart';

abstract class LessonQuizRepository {
  Stream<Either<AppErrorModel, LessonQuizEntity>> streamLessonQuiz({
    required String lessonId,
  });

  Future<Either<AppErrorModel, Unit>> createQuestion({
    required String lessonId,
    required String questionText,
    required int degree,
    required List<String> choices,
    LessonQuizQuestionImageFile? image,
  });

  Future<Either<AppErrorModel, Unit>> updateQuestion({
    required String lessonId,
    required String questionId,
    required String questionText,
    required int degree,
    required List<String> choices,
    LessonQuizQuestionImageFile? newImage,
    bool removeCurrentImage = false,
  });

  Future<Either<AppErrorModel, Unit>> deleteQuestion({
    required String lessonId,
    required String questionId,
  });

  Future<Either<AppErrorModel, Unit>> saveCorrectAnswers({
    required String lessonId,
    required Map<String, int> correctChoiceIndexes,
  });
}
