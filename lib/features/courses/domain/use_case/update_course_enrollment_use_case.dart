import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/repositories/courses_repository.dart';
import 'package:dartz/dartz.dart';

class UpdateCourseEnrollmentUseCase {
  const UpdateCourseEnrollmentUseCase({required CoursesRepository repository})
    : _repository = repository;

  final CoursesRepository _repository;

  Future<Either<AppErrorModel, Unit>> call({
    required String courseId,
    required String studentId,
    required bool isEnrolled,
  }) {
    return _repository.updateEnrollment(
      courseId: courseId,
      studentId: studentId,
      isEnrolled: isEnrolled,
    );
  }
}
