import 'package:bta3_physia_admin/features/grades/data/models/grade_model.dart';

abstract interface class GradesRemoteDataSource {
  /// Returns every grade with its `isActive` state.
  Future<List<GradeModel>> getGrades();

  /// Returns only the grades whose `isActive` is true.
  Future<List<GradeModel>> getActiveGrades();

  /// Returns only the grades whose `isActive` is false.
  Future<List<GradeModel>> getInactiveGrades();

  Future<void> addGrade({required String name, required int displayOrder});

  Future<void> renameGrade({required String gradeId, required String name});

  Future<void> setGradeActive({
    required String gradeId,
    required bool isActive,
  });
}
