import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_state/skeleton_card.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class CoursesLoadingState extends StatelessWidget {
  const CoursesLoadingState({super.key});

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
            title: 'جارٍ تحميل الكورسات',
          ),
        ),
        verticalSpace(24),
        Shimmer.fromColors(
          baseColor: ColorPalette.fieldFill,
          highlightColor: ColorPalette.teal400,
          child: Column(
            children: [SkeletonCard(), verticalSpace(12), SkeletonCard()],
          ),
        ),
      ],
    );
  }
}
