import 'package:bta3_physia_admin/core/helper/grade_name_helpers.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/view_exams_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/view_exams_state.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:flutter/material.dart';

class ExamViewFilters extends StatelessWidget {
  const ExamViewFilters({
    super.key,
    required this.cubit,
    required this.state,
    required this.onPickGrade,
    required this.onPickStatus,
  });

  final ViewExamsCubit cubit;
  final ViewExamsState state;
  final VoidCallback onPickGrade;
  final VoidCallback onPickStatus;

  @override
  Widget build(BuildContext context) {
    final List<GradeEntity> grades = switch (state) {
      ViewExamsSuccess(:final grades) => grades,
      ViewExamsEmpty(:final grades) => grades,
      _ => const <GradeEntity>[],
    };

    final String gradeLabel = cubit.selectedGradeId.isEmpty
        ? 'كل الصفوف'
        : gradeNameOf(grades, cubit.selectedGradeId);

    final String statusLabel = cubit.selectedStatus?.label ?? 'كل الحالات';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: AppActionTile(title: gradeLabel, onTap: onPickGrade),
        ),
        horizontalSpace(10),
        Expanded(
          child: AppActionTile(title: statusLabel, onTap: onPickStatus),
        ),
      ],
    );
  }
}
