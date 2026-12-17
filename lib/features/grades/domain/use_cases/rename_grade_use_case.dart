import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/grades/domain/repositories/grades_repository.dart';
import 'package:dartz/dartz.dart';

class RenameGradeUseCase {
  final GradesRepository _gradesRepository;

  const RenameGradeUseCase({required GradesRepository gradesRepository})
    : _gradesRepository = gradesRepository;

  Future<Either<AppErrorModel, void>> call({
    required String gradeId,
    required String name,
  }) {
    return _gradesRepository.renameGrade(gradeId: gradeId, name: name);
  }
}
