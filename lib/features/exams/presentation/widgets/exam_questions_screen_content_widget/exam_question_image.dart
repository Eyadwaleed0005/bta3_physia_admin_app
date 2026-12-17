import 'dart:io';
import 'dart:ui';

import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamQuestionImage extends StatelessWidget {
  const ExamQuestionImage({
    super.key,
    required this.imageUrl,
    required this.onTap,
  });

  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.trim().isEmpty) {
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
                  'إضافة صورة للسؤال',
                  textAlign: TextAlign.center,
                  style: AppTextStyle.font16TextSecondaryBoldTajawal(),
                ),
                verticalSpace(4),
                Text(
                  'صورة كاملة أو رسم توضيحي · JPG أو PNG',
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
            ClipRRect(
              borderRadius: BorderRadius.circular(22.r),
              child: AspectRatio(aspectRatio: 1.8, child: _buildImage()),
            ),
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

  Widget _buildImage() {
    if (imageUrl.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        placeholder: (BuildContext context, String url) {
          return Container(
            color: ColorPalette.fieldFill,
            alignment: Alignment.center,
            child: const CircularProgressIndicator(color: ColorPalette.teal200),
          );
        },
        errorWidget: (BuildContext context, String url, Object error) {
          return _brokenImage();
        },
      );
    }

    return Image.file(
      File(imageUrl),
      fit: BoxFit.cover,
      errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
        return _brokenImage();
      },
    );
  }

  Widget _brokenImage() {
    return Container(
      color: ColorPalette.fieldFill,
      alignment: Alignment.center,
      child: Icon(
        Icons.broken_image_outlined,
        size: 40.r,
        color: ColorPalette.teal200,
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
