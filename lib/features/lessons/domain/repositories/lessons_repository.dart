import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/lessons/domain/entities/lesson_entity.dart';
import 'package:dartz/dartz.dart';

abstract class LessonsRepository {
  Future<Either<AppErrorModel, List<LessonEntity>>> getLessons();

  Future<Either<AppErrorModel, LessonEntity>> getLessonById({
    required String lessonId,
  });

  Stream<Either<AppErrorModel, List<LessonEntity>>> streamLessons({
    required String courseId,
  });

  Future<Either<AppErrorModel, Unit>> createLesson({
    required LessonEntity lesson,
    String? localPdfFilePath,
  });

  Future<Either<AppErrorModel, Unit>> updateLesson({
    required LessonEntity lesson,
    String? replacementPdfFilePath,
    bool removeExistingPdf = false,
  });

  Future<Either<AppErrorModel, Unit>> deleteLesson({required String lessonId});
}
