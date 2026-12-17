import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class ExamShimmer extends StatelessWidget {
  const ExamShimmer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: ColorPalette.fieldFill,
      highlightColor: ColorPalette.teal400,
      child: child,
    );
  }
}

class ExamSkeletonBox extends StatelessWidget {
  const ExamSkeletonBox({
    super.key,
    required this.height,
    this.width,
    this.radius = 20,
  });

  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width?.w ?? double.infinity,
      height: height.h,
      decoration: BoxDecoration(
        color: ColorPalette.fieldFill,
        borderRadius: BorderRadius.circular(radius.r),
      ),
    );
  }
}
