import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/repositories/grades_repository.dart';
import 'package:dartz/dartz.dart';

class GetInactiveGradesUseCase {
  final GradesRepository _gradesRepository;

  const GetInactiveGradesUseCase({required GradesRepository gradesRepository})
    : _gradesRepository = gradesRepository;

  Future<Either<AppErrorModel, List<GradeEntity>>> call() {
    return _gradesRepository.getInactiveGrades();
  }
}
