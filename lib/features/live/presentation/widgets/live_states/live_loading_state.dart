import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/core/widgets/app_shimmer.dart';
import 'package:flutter/material.dart';

class LiveLoadingState extends StatelessWidget {
  const LiveLoadingState({super.key});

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
            title: 'جارٍ تحميل البث...',
          ),
        ),
        verticalSpace(24),
        AppShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppSkeletonBox(height: 190, radius: 24),
              verticalSpace(14),
              const AppSkeletonBox(height: 60),
              verticalSpace(10),
              const AppSkeletonBox(height: 60),
            ],
          ),
        ),
      ],
    );
  }
}
