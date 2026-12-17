import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_image_file.dart';
import 'package:dartz/dartz.dart';

abstract class CoursesRepository {
  Future<Either<AppErrorModel, List<CourseEntity>>> getCourses();

  Future<Either<AppErrorModel, CourseEntity>> getCourseById({
    required String courseId,
  });

  Future<Either<AppErrorModel, Unit>> createCourse({
    required CourseEntity course,
    CourseImageFile? image,
  });

  Future<Either<AppErrorModel, Unit>> updateCourse({
    required CourseEntity course,
    CourseImageFile? image,
    bool removeCurrentImage = false,
  });

  Future<Either<AppErrorModel, Unit>> updateEnrollment({
    required String courseId,
    required String studentId,
    required bool isEnrolled,
  });

  Future<Either<AppErrorModel, Unit>> deleteCourse({required String courseId});
}
