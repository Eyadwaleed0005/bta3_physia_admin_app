import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/domain/repositories/courses_repository.dart';
import 'package:dartz/dartz.dart';

class GetCourseByIdUseCase {
  const GetCourseByIdUseCase({required CoursesRepository repository})
    : _repository = repository;

  final CoursesRepository _repository;

  Future<Either<AppErrorModel, CourseEntity>> call({required String courseId}) {
    return _repository.getCourseById(courseId: courseId);
  }
}
