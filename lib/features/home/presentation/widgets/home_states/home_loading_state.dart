import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/core/widgets/app_shimmer.dart';
import 'package:flutter/material.dart';

/// Shown while both dashboard sections are still loading for the first time.
/// Once one section resolves, each section renders its own loading skeleton.
class HomeLoadingState extends StatelessWidget {
  const HomeLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        verticalSpace(6),
        const Center(
          child: AppLoadingIndicator(
            color: ColorPalette.teal200,
            size: 18,
            title: 'جارٍ تحميل البيانات...',
          ),
        ),
        verticalSpace(24),
        AppShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppSkeletonBox(height: 112, radius: 24),
              verticalSpace(22),
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppSkeletonBox(width: 170, height: 18, radius: 12),
              ),
              verticalSpace(14),
              const AppSkeletonBox(height: 132, radius: 24),
              verticalSpace(14),
              const AppSkeletonBox(height: 132, radius: 24),
            ],
          ),
        ),
      ],
    );
  }
}
