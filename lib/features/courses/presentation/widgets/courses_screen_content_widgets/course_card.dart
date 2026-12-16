import 'package:bta3_physia_admin/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/courses_screen_content_widgets/course_cover.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/courses_screen_content_widgets/course_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseCard extends StatelessWidget {
  const CourseCard({
    super.key,
    required this.course,
    required this.gradeLabel,
    required this.onTap,
  });

  final CourseEntity course;
  final String gradeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(24.r);

    return Material(
      color: ColorPalette.fieldFill,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: ColorPalette.fieldBorder, width: 1.w),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              CourseCover(coverSource: course.imageUrl ?? ''),
              verticalSpace(12),
              Text(
                course.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.start,
                style: AppTextStyle.font18TextLightBoldTajawal(),
              ),
              verticalSpace(4),
              Text(
                gradeLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.font14TextMutedRegularTajawal(),
              ),
              verticalSpace(4),
              CourseStatusBadge(isPublished: course.isPublished),
              verticalSpace(10),
              if (course.isFree)
                Text(
                  'متاح مجانًا لجميع طلاب الصف',
                  style: AppTextStyle.font13TextHighLightBoldTajawal(),
                )
              else
                Row(
                  children: [
                    Text(
                      toArabicNumbers(course.subscriberCount),
                      style: AppTextStyle.font16TextLightBoldTajawal(),
                    ),
                    horizontalSpace(4),
                    Text(
                      'مشترك حاليًا',
                      style: AppTextStyle.font12TextMutedRegularTajawal(),
                    ),
                  ],
                ),
              verticalSpace(10),
              Row(
                children: [
                  Text(
                    'عرض التفاصيل',
                    style: AppTextStyle.font13TextSecondaryBoldTajawal(),
                  ),
                  horizontalSpace(4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18.r,
                    color: ColorPalette.teal200,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
