import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/data/data_sources/lesson_quiz_remote_data_source.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/data/models/lesson_quiz_question_model.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_entity.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_entity.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_image_file.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/repositories/lesson_quiz_repository.dart';
import 'package:dartz/dartz.dart';

class LessonQuizRepositoryImpl implements LessonQuizRepository {
  const LessonQuizRepositoryImpl({
    required LessonQuizRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final LessonQuizRemoteDataSource _remoteDataSource;

  @override
  Stream<Either<AppErrorModel, LessonQuizEntity>> streamLessonQuiz({
    required String lessonId,
  }) async* {
    try {
      await for (final questionModels in _remoteDataSource.streamQuestions(
        lessonId: lessonId,
      )) {
        final questions = questionModels
            .map((model) => model.toEntity())
            .toList(growable: false);

        yield right(
          LessonQuizEntity(
            lessonId: lessonId,
            questions: List<LessonQuizQuestionEntity>.unmodifiable(questions),
          ),
        );
      }
    } catch (error) {
      yield left(FirebaseErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<AppErrorModel, Unit>> createQuestion({
    required String lessonId,
    required String questionText,
    required int degree,
    required List<String> choices,
    LessonQuizQuestionImageFile? image,
  }) async {
    try {
      final questionModel = LessonQuizQuestionModel(
        questionId: '',
        lessonId: lessonId,
        questionText: questionText,
        degree: degree,
        choices: List<String>.unmodifiable(choices),
        correctChoiceIndex: null,
      );

      await _remoteDataSource.createQuestion(
        question: questionModel,
        image: image,
      );

      return right(unit);
    } catch (error) {
      return left(FirebaseErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<AppErrorModel, Unit>> updateQuestion({
    required String lessonId,
    required String questionId,
    required String questionText,
    required int degree,
    required List<String> choices,
    LessonQuizQuestionImageFile? newImage,
    bool removeCurrentImage = false,
  }) async {
    try {
      final questionModel = LessonQuizQuestionModel(
        questionId: questionId,
        lessonId: lessonId,
        questionText: questionText,
        degree: degree,
        choices: List<String>.unmodifiable(choices),
        correctChoiceIndex: null,
      );

      await _remoteDataSource.updateQuestion(
        question: questionModel,
        newImage: newImage,
        removeCurrentImage: removeCurrentImage,
      );

      return right(unit);
    } catch (error) {
      return left(FirebaseErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<AppErrorModel, Unit>> deleteQuestion({
    required String lessonId,
    required String questionId,
  }) async {
    try {
      await _remoteDataSource.deleteQuestion(
        lessonId: lessonId,
        questionId: questionId,
      );

      return right(unit);
    } catch (error) {
      return left(FirebaseErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<AppErrorModel, Unit>> saveCorrectAnswers({
    required String lessonId,
    required Map<String, int> correctChoiceIndexes,
  }) async {
    try {
      await _remoteDataSource.saveCorrectAnswers(
        lessonId: lessonId,
        correctChoiceIndexes: Map<String, int>.unmodifiable(
          correctChoiceIndexes,
        ),
      );

      return right(unit);
    } catch (error) {
      return left(FirebaseErrorHandler.handle(error));
    }
  }
}
