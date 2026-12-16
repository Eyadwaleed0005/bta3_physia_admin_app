import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/lessons/domain/entities/lesson_entity.dart';
import 'package:bta3_physia_admin/features/lessons/domain/repositories/lessons_repository.dart';
import 'package:dartz/dartz.dart';

class StreamLessonsUseCase {
  const StreamLessonsUseCase({required LessonsRepository repository})
    : _repository = repository;

  final LessonsRepository _repository;

  Stream<Either<AppErrorModel, List<LessonEntity>>> call({
    required String courseId,
  }) {
    return _repository.streamLessons(courseId: courseId);
  }
}
