import 'package:bta3_physia_admin/features/lessons_quiz/data/models/lesson_quiz_question_model.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_image_file.dart';

abstract class LessonQuizRemoteDataSource {
  Stream<List<LessonQuizQuestionModel>> streamQuestions({
    required String lessonId,
  });

  Future<void> createQuestion({
    required LessonQuizQuestionModel question,
    LessonQuizQuestionImageFile? image,
  });

  Future<void> updateQuestion({
    required LessonQuizQuestionModel question,
    LessonQuizQuestionImageFile? newImage,
    bool removeCurrentImage = false,
  });

  Future<void> deleteQuestion({
    required String lessonId,
    required String questionId,
  });

  Future<void> saveCorrectAnswers({
    required String lessonId,
    required Map<String, int> correctChoiceIndexes,
  });
}
