import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';

String gradeNameOf(List<GradeEntity> grades, String gradeId) {
  final String normalizedGradeId = gradeId.trim();

  for (final GradeEntity grade in grades) {
    if (grade.gradeId == normalizedGradeId) {
      return grade.name;
    }
  }

  return normalizedGradeId.isEmpty ? 'اختر الصف الدراسي' : 'صف غير مفعّل';
}
