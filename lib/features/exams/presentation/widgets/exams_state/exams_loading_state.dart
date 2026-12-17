import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exams_state/exam_shimmer_skeleton.dart';
import 'package:flutter/material.dart';

class ExamsLoadingState extends StatelessWidget {
  const ExamsLoadingState({super.key});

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
            title: 'جارٍ تحميل الامتحانات',
          ),
        ),
        verticalSpace(24),
        ExamShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const ExamSkeletonBox(height: 72),
              verticalSpace(10),
              const ExamSkeletonBox(height: 72),
              verticalSpace(16),
              const ExamSkeletonBox(height: 118, radius: 24),
            ],
          ),
        ),
      ],
    );
  }
}
