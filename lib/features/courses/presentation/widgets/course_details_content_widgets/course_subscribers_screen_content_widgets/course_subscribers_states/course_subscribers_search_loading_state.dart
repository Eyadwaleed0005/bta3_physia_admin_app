import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/core/widgets/app_shimmer.dart';
import 'package:flutter/material.dart';

class CourseSubscribersSearchLoadingState extends StatelessWidget {
  const CourseSubscribersSearchLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Center(
          child: AppLoadingIndicator(
            color: ColorPalette.teal200,
            size: 16,
            title: 'جارٍ تحميل الطلاب',
          ),
        ),
        verticalSpace(14),
        AppShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppSkeletonBox(height: 56),
              verticalSpace(8),
              const AppSkeletonBox(height: 56),
            ],
          ),
        ),
      ],
    );
  }
}
