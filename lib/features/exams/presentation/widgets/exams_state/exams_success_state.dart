import 'package:bta3_physia_admin/app/routes/app_images_routes.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_model.dart';
import 'package:flutter/material.dart';

class ExamsSuccessState extends StatelessWidget {
  const ExamsSuccessState({
    super.key,
    required this.exams,
    required this.onExamTap,
  });

  final List<ExamModel> exams;
  final ValueChanged<ExamModel> onExamTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: exams.length,
          separatorBuilder: (BuildContext context, int index) =>
              verticalSpace(10),
          itemBuilder: (BuildContext context, int index) {
            final ExamModel exam = exams[index];

            return AppActionTile(
              svgPath: AppImage().blueChart,
              title: exam.title,
              subtitle: exam.statusLabel,
              onTap: () => onExamTap(exam),
            );
          },
        ),
        verticalSpace(16),
        const AppInfoCard(
          color: ColorPalette.panelGlass,
          title: 'يمكنك نشر أكثر من امتحان',
          text: 'لكل امتحان صفحته ووقته ومحاولات طلابه، بصورة مستقلة عن الكورسات.',
        ),
      ],
    );
  }
}
