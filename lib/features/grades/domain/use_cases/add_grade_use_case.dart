import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/grades/domain/repositories/grades_repository.dart';
import 'package:dartz/dartz.dart';

class AddGradeUseCase {
  final GradesRepository _gradesRepository;

  const AddGradeUseCase({required GradesRepository gradesRepository})
    : _gradesRepository = gradesRepository;

  Future<Either<AppErrorModel, void>> call({
    required String name,
    required int displayOrder,
  }) {
    return _gradesRepository.addGrade(name: name, displayOrder: displayOrder);
  }
}
