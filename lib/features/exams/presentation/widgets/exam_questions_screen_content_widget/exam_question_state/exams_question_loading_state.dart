import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exams_state/exam_shimmer_skeleton.dart';
import 'package:flutter/material.dart';

class ExamsQuestionLoadingState extends StatelessWidget {
  const ExamsQuestionLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Center(
          child: AppLoadingIndicator(
            color: ColorPalette.teal200,
            size: 18,
            title: 'جارٍ تحميل الأسئله',
          ),
        ),
        verticalSpace(24),
        ExamShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const ExamSkeletonBox(height: 26),
              verticalSpace(14),
              const ExamSkeletonBox(height: 120, radius: 22),
              verticalSpace(14),
              const ExamSkeletonBox(height: 60),
              verticalSpace(10),
              const ExamSkeletonBox(height: 60),
              verticalSpace(16),
              const ExamSkeletonBox(height: 52),
              verticalSpace(10),
              const ExamSkeletonBox(height: 52),
            ],
          ),
        ),
      ],
    );
  }
}
