import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/presentation/cubit/grades_state.dart';
import 'package:bta3_physia_admin/features/grades/presentation/widgets/grades_screen_content_widgets/grade_card.dart';
import 'package:flutter/material.dart';

class GradesSuccessState extends StatelessWidget {
  final GradesState state;
  final ValueChanged<GradeEntity> onOpenGrade;

  const new({super.key, required this.state, required this.onOpenGrade});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: state.grades.length,
          itemBuilder: (BuildContext context, int index) {
            final GradeEntity grade = state.grades[index];

            return GradeCard(grade: grade, onTap: () => onOpenGrade(grade));
          },
          separatorBuilder: (BuildContext context, int index) =>
              verticalSpace(12),
        ),
        verticalSpace(12),
        AppInfoCard(
          color: ColorPalette.panelGlass,

          title: 'قائمة واحدة في التطبيقين',
          text:
              'تستخدم الصفوف نفسها في التسجيل والفلترة والكورسات '
              'والامتحانات والنتائج.',

          titleStyle: AppTextStyle.font16TextSecondaryBoldTajawal(),
        ),
      ],
    );
  }
}
