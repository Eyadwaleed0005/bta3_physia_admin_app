import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/helper/grade_name_helpers.dart';
import 'package:bta3_physia_admin/features/exams/domain/entities/exam_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:flutter/material.dart';

class ExamInfoCard extends StatelessWidget {
  const ExamInfoCard({super.key, required this.exam, required this.grades});

  final ExamEntity exam;
  final List<GradeEntity> grades;

  @override
  Widget build(BuildContext context) {
    return AppInfoCard(
      title: 'بيانات الامتحان',
      color: ColorPalette.panelGlass,
      text:
          'الصف: ${gradeNameOf(grades, exam.gradeId)}\n'
          'المدة: ${exam.durationLabel}\n'
          'عدد الأسئلة: ${exam.questionCountLabel}\n'
          'الدرجة النهائية: ${exam.totalScoreLabel}\n'
          'المشاركون: ${exam.participantsLabel}',
    );
  }
}
