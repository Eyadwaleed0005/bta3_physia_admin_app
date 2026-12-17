import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';

abstract class LessonsRemoteDataSource {
  Future<List<LessonModel>> getLessons();

  Future<LessonModel> getLessonById({required String lessonId});

  Stream<List<LessonModel>> streamLessons({required String courseId});

  Future<void> createLesson({
    required LessonModel lesson,
    String? localPdfFilePath,
  });

  Future<void> updateLesson({
    required LessonModel lesson,
    String? replacementPdfFilePath,
    bool removeExistingPdf = false,
  });

  Future<void> deleteLesson({required String lessonId});
}
