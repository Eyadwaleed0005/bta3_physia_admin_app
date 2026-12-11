import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exams_state/exam_shimmer_skeleton.dart';
import 'package:flutter/material.dart';

class ExamResultAttemptsLoadingState extends StatelessWidget {
  const ExamResultAttemptsLoadingState({
    super.key,
    this.title = 'جارٍ تحميل المحاولات',
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: AppLoadingIndicator(
            color: ColorPalette.teal200,
            size: 18,
            title: title,
          ),
        ),
        verticalSpace(24),
        ExamShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const ExamSkeletonBox(height: 62),
              verticalSpace(10),
              const ExamSkeletonBox(height: 62),
              verticalSpace(16),
              const ExamSkeletonBox(height: 118, radius: 24),
            ],
          ),
        ),
      ],
    );
  }
}
