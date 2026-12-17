import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:dartz/dartz.dart';

abstract interface class GradesRepository {
  /// Returns every grade with its `isActive` state.
  Future<Either<AppErrorModel, List<GradeEntity>>> getGrades();

  /// Returns only the grades whose `isActive` is true.
  Future<Either<AppErrorModel, List<GradeEntity>>> getActiveGrades();

  /// Returns only the grades whose `isActive` is false.
  Future<Either<AppErrorModel, List<GradeEntity>>> getInactiveGrades();

  Future<Either<AppErrorModel, void>> addGrade({
    required String name,
    required int displayOrder,
  });

  Future<Either<AppErrorModel, void>> renameGrade({
    required String gradeId,
    required String name,
  });

  Future<Either<AppErrorModel, void>> setGradeActive({
    required String gradeId,
    required bool isActive,
  });
}
