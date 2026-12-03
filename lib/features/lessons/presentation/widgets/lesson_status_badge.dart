import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonStatusBadge extends StatelessWidget {
  const LessonStatusBadge({super.key, required this.isPublished});

  final bool isPublished;

  @override
  Widget build(BuildContext context) {
    final bool published = isPublished;
    final Color color = published ? ColorPalette.accent : ColorPalette.error;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(color: color.withValues(alpha: 0.55), width: 1.w),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            published ? Icons.visibility_rounded : Icons.visibility_off_rounded,
            size: 13.r,
            color: color,
          ),
          horizontalSpace(4),
          Text(
            published ? 'منشور' : 'غير منشور',
            style: AppTextStyle.font11TextHighlightBoldTajawal().copyWith(
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
