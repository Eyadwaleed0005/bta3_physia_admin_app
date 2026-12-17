import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/grades/domain/repositories/grades_repository.dart';
import 'package:dartz/dartz.dart';

class SetGradeActiveUseCase {
  final GradesRepository _gradesRepository;

  const SetGradeActiveUseCase({required GradesRepository gradesRepository})
    : _gradesRepository = gradesRepository;

  Future<Either<AppErrorModel, void>> call({
    required String gradeId,
    required bool isActive,
  }) {
    return _gradesRepository.setGradeActive(
      gradeId: gradeId,
      isActive: isActive,
    );
  }
}
