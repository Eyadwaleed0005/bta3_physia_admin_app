import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_image_file.dart';
import 'package:bta3_physia_admin/features/courses/domain/repositories/courses_repository.dart';
import 'package:dartz/dartz.dart';

class UpdateCourseUseCase {
  const UpdateCourseUseCase({required CoursesRepository repository})
    : _repository = repository;

  final CoursesRepository _repository;

  Future<Either<AppErrorModel, Unit>> call({
    required CourseEntity course,
    CourseImageFile? image,
    bool removeCurrentImage = false,
  }) {
    return _repository.updateCourse(
      course: course,
      image: image,
      removeCurrentImage: removeCurrentImage,
    );
  }
}
