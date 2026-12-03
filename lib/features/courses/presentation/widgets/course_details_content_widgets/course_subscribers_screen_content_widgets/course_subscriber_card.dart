import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseSubscriberCard extends StatelessWidget {
  const CourseSubscriberCard({
    super.key,
    required this.subscriber,
    required this.onTap,
  });

  final CourseSubscriberModel subscriber;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(24.r);
    final Color statusColor = subscriber.isBlocked
        ? ColorPalette.error
        : ColorPalette.teal200;

    return Material(
      color: ColorPalette.fieldFill,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: ColorPalette.fieldBorder, width: 1.w),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42.r,
                height: 42.r,
                decoration: const BoxDecoration(
                  color: ColorPalette.panelGlass,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  size: 22.r,
                  color: ColorPalette.teal200,
                ),
              ),
              horizontalSpace(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      subscriber.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.font16TextLightBoldTajawal(),
                    ),
                    verticalSpace(4),
                    Text(
                      subscriber.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.font12TextMutedRegularTajawal(),
                    ),
                    verticalSpace(6),
                    Wrap(
                      spacing: 10.w,
                      runSpacing: 4.h,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          subscriber.gradeLabel,
                          style: AppTextStyle.font12TextMutedRegularTajawal(),
                        ),
                        Text(
                          subscriber.statusLabel,
                          style: AppTextStyle.font12TextSecondaryBoldTajawal()
                              .copyWith(color: statusColor),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              horizontalSpace(8),
              Icon(
                Icons.chevron_right_rounded,
                size: 24.r,
                color: ColorPalette.teal200,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
