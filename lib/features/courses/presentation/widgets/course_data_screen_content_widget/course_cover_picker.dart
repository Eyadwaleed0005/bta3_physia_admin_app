import 'dart:ui' show PathMetric;

import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/courses_screen_content_widgets/course_cover.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseCoverPicker extends StatelessWidget {
  const CourseCoverPicker({
    super.key,
    required this.coverSource,
    required this.onTap,
    this.emptyTitle = 'إضافة غلاف الكورس',
    this.emptySubtitle = 'حدّد صورة PNG أو JPG',
  });

  final String coverSource;
  final VoidCallback onTap;
  final String emptyTitle;
  final String emptySubtitle;

  @override
  Widget build(BuildContext context) {
    if (coverSource.trim().isEmpty) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22.r),
        child: CustomPaint(
          painter: _DashedBorderPainter(
            color: ColorPalette.fieldBorder,
            radius: 22.r,
            strokeWidth: 1.2.w,
            dashLength: 7.w,
            gapLength: 5.w,
          ),
          child: Container(
            height: 190.h,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            decoration: BoxDecoration(
              color: ColorPalette.panelGlass,
              borderRadius: BorderRadius.circular(22.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.add_rounded,
                  size: 34.r,
                  color: ColorPalette.teal200,
                ),
                verticalSpace(8),
                Text(
                  emptyTitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.font16TextSecondaryBoldTajawal(),
                ),
                verticalSpace(4),
                Text(
                  emptySubtitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.font12TextMutedRegularTajawal(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22.r),
        child: Stack(
          children: [
            CourseCover(coverSource: coverSource),
            PositionedDirectional(
              bottom: 12.h,
              end: 12.w,
              child: Container(
                width: 40.r,
                height: 40.r,
                decoration: const BoxDecoration(
                  color: ColorPalette.accent,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.edit_rounded,
                  size: 20.r,
                  color: ColorPalette.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    required this.dashLength,
    required this.gapLength,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );

    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0;

      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + dashLength),
          paint,
        );
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) {
    return color != oldDelegate.color ||
        radius != oldDelegate.radius ||
        strokeWidth != oldDelegate.strokeWidth ||
        dashLength != oldDelegate.dashLength ||
        gapLength != oldDelegate.gapLength;
  }
}
