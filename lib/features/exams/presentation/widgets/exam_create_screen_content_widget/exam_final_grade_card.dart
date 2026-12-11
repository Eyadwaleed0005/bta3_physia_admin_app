import 'package:bta3_physia_admin/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamFinalGradeCard extends StatelessWidget {
  const ExamFinalGradeCard({super.key, required this.totalScore});

  final int totalScore;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: ColorPalette.panelGlass,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: ColorPalette.fieldBorder, width: 1.w),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الدرجة النهائية',
            style: AppTextStyle.font16TextSecondaryBoldTajawal(),
          ),

          Text(
            toArabicNumbers(totalScore),
            style: AppTextStyle.font30TextLightBoldTajawal().copyWith(
              color: ColorPalette.accent,
            ),
          ),
        ],
      ),
    );
  }
}
