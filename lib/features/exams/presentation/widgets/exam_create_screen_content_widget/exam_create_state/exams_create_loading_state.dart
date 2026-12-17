import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exams_state/exam_shimmer_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamsCreateLoadingState extends StatelessWidget {
  const ExamsCreateLoadingState({
    super.key,
    this.title = 'إنشاء امتحان',
    this.subtitle = 'بيانات الامتحان وأسئلته',
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          child: CustomScreenHeader(
            title: title,
            subtitle: subtitle,
            onBack: () => Navigator.of(context).pop(),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 28.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Center(
                  child: AppLoadingIndicator(
                    color: ColorPalette.teal200,
                    size: 18,
                    title: 'جارٍ تحميل الامتحان',
                  ),
                ),
                verticalSpace(24),
                ExamShimmer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const ExamSkeletonBox(height: 58),
                      verticalSpace(14),
                      const ExamSkeletonBox(height: 60),
                      verticalSpace(14),
                      const ExamSkeletonBox(height: 58),
                      verticalSpace(16),
                      const ExamSkeletonBox(height: 48),
                      verticalSpace(10),
                      const ExamSkeletonBox(height: 74),
                      verticalSpace(16),
                      const ExamSkeletonBox(height: 78, radius: 22),
                      verticalSpace(18),
                      const ExamSkeletonBox(height: 52),
                      verticalSpace(10),
                      const ExamSkeletonBox(height: 52),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
