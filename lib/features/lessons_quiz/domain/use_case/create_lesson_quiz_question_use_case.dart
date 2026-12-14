import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_image_file.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/repositories/lesson_quiz_repository.dart';
import 'package:dartz/dartz.dart';

class CreateLessonQuizQuestionUseCase {
  const CreateLessonQuizQuestionUseCase(this._repository);

  final LessonQuizRepository _repository;

  Future<Either<AppErrorModel, Unit>> call({
    required String lessonId,
    required String questionText,
    required int degree,
    required List<String> choices,
    LessonQuizQuestionImageFile? image,
  }) {
    final normalizedChoices = choices
        .map((choice) => choice.trim())
        .toList(growable: false);

    return _repository.createQuestion(
      lessonId: lessonId.trim(),
      questionText: questionText.trim(),
      degree: degree,
      choices: normalizedChoices,
      image: image,
    );
  }
}
