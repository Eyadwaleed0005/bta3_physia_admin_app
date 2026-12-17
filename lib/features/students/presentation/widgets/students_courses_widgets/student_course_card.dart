import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StudentCourseCard extends StatelessWidget {
  const StudentCourseCard({
    super.key,
    required this.course,
    required this.isActive,
    required this.isBusy,
    required this.openDialog,
  });

  final CourseEntity course;
  final bool isActive;
  final bool isBusy;
  final VoidCallback openDialog;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: ColorPalette.fieldFill,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: ColorPalette.fieldBorder, width: 1.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(course.name, style: AppTextStyle.font16TextLightBoldTajawal()),
          verticalSpace(6),
          Text(
            isActive ? 'مفعّل للطالب' : 'غير مفعّل',
            style: AppTextStyle.font12TextMutedRegularTajawal(),
          ),
          verticalSpace(18),
          CustomButton(
            text: isActive ? 'إلغاء التفعيل' : 'تفعيل الكورس',
            onPressed: isBusy ? null : openDialog,
            isLoading: isBusy,
            height: 48.h,
            background: isActive ? ColorPalette.panelGlass : ColorPalette.accent,
            foreground: isActive
                ? ColorPalette.textLight
                : ColorPalette.textPrimary,
            borderRadius: 24.r,
            textStyle: AppTextStyle.font18TextPrimaryBoldTajawal(),
          ),
        ],
      ),
    );
  }
}
