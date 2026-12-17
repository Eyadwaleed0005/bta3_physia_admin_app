import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StudentCard extends StatelessWidget {
  const StudentCard({
    super.key,
    required this.student,
    required this.gradeLabel,
    required this.onTap,
  });

  final StudentEntity student;
  final String gradeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ColorPalette.fieldFill,
      borderRadius: BorderRadius.circular(24.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: ColorPalette.fieldBorder, width: 1.w),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      student.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.font16TextLightBoldTajawal(),
                    ),
                    verticalSpace(8),
                    Text(
                      student.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.font13TextMutedRegularTajawal(),
                    ),
                    verticalSpace(10),
                    Row(
                      children: [
                        Text(
                          student.statusLabel,
                          maxLines: 1,
                          style: AppTextStyle.font13TextSecondaryBoldTajawal()
                              .copyWith(
                                color: student.isLoggedIn
                                    ? ColorPalette.teal200
                                    : ColorPalette.orange300,
                                decoration: TextDecoration.underline,
                                decorationColor: student.isLoggedIn
                                    ? ColorPalette.teal200
                                    : ColorPalette.orange300,
                              ),
                        ),
                        horizontalSpace(12),
                        Flexible(
                          child: Text(
                            gradeLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.font13TextMutedRegularTajawal(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              horizontalSpace(14),
              _ManageAvatar(isLoggedIn: student.isLoggedIn),
            ],
          ),
        ),
      ),
    );
  }
}

class _ManageAvatar extends StatelessWidget {
  const _ManageAvatar({required this.isLoggedIn});

  final bool isLoggedIn;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54.r,
      height: 54.r,
      decoration: BoxDecoration(
        color: ColorPalette.fieldFill,
        shape: BoxShape.circle,
        border: Border.all(
          color: isLoggedIn
              ? ColorPalette.teal200.withValues(alpha: 0.55)
              : ColorPalette.orange300.withValues(alpha: 0.55),
          width: 1.2.w,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.settings_rounded,
          size: 24.r,
          color: isLoggedIn ? ColorPalette.teal200 : ColorPalette.orange300,
        ),
      ),
    );
  }
}
