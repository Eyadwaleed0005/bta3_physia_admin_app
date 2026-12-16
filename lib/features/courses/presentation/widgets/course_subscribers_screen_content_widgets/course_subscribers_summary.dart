import 'package:bta3_physia_admin/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseSubscribersSummary extends StatelessWidget {
  const CourseSubscribersSummary({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(24.r);

    return Material(
      color: ColorPalette.fieldFill,
      borderRadius: radius,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: ColorPalette.panelGlass,
          borderRadius: radius,
          border: Border.all(color: ColorPalette.fieldBorder, width: 1.w),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'المشتركون الحاليون',
                    style: AppTextStyle.font14TextLightBoldTajawal(),
                  ),
                ),
                horizontalSpace(10),
                Icon(
                  Icons.people_outline_rounded,
                  size: 26.r,
                  color: ColorPalette.teal200,
                ),
              ],
            ),
            verticalSpace(10),
            Text(
              toArabicNumbers(count),
              style: AppTextStyle.font36TextHighLightBoldTajawal(),
            ),
            verticalSpace(4),
            Text(
              'التفعيلات الحالية لهذا الكورس فقط',
              style: AppTextStyle.font12TextMutedRegularTajawal(),
            ),
          ],
        ),
      ),
    );
  }
}
