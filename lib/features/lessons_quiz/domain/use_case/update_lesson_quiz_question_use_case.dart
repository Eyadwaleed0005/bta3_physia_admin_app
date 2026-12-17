import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_image_file.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/repositories/lesson_quiz_repository.dart';
import 'package:dartz/dartz.dart';

class UpdateLessonQuizQuestionUseCase {
  const UpdateLessonQuizQuestionUseCase(this._repository);

  final LessonQuizRepository _repository;

  Future<Either<AppErrorModel, Unit>> call({
    required String lessonId,
    required String questionId,
    required String questionText,
    required int degree,
    required List<String> choices,
    LessonQuizQuestionImageFile? newImage,
    bool removeCurrentImage = false,
  }) {
    final normalizedChoices = choices
        .map((choice) => choice.trim())
        .toList(growable: false);

    return _repository.updateQuestion(
      lessonId: lessonId.trim(),
      questionId: questionId.trim(),
      questionText: questionText.trim(),
      degree: degree,
      choices: normalizedChoices,
      newImage: newImage,
      removeCurrentImage: removeCurrentImage,
    );
  }
}
