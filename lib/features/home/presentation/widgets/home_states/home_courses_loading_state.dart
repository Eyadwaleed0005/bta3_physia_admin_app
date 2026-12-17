import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/widgets/app_shimmer.dart';
import 'package:flutter/material.dart';

class HomeCoursesLoadingState extends StatelessWidget {
  const HomeCoursesLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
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
    );
  }
}
