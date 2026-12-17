import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SearchResultTile extends StatelessWidget {
  const SearchResultTile({
    super.key,
    required this.student,
    required this.studentLabel,
    required this.gradeLabel,
    required this.isSubscribed,
    required this.canSubscribe,
    required this.onTap,
  });

  final StudentEntity student;
  final String studentLabel;
  final String gradeLabel;
  final bool isSubscribed;
  final bool canSubscribe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(16.r);
    final Color statusColor = student.isLoggedIn
        ? ColorPalette.teal200
        : ColorPalette.orange300;

    return Material(
      color: ColorPalette.fieldFill,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: ColorPalette.fieldBorder, width: 1.w),
          ),
          child: Row(
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                decoration: const BoxDecoration(
                  color: ColorPalette.panelGlass,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  size: 20.r,
                  color: ColorPalette.teal200,
                ),
              ),
              horizontalSpace(10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            student.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.font15TextLightBoldTajawal(),
                          ),
                        ),
                        Flexible(
                          child: Text(
                            studentLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.font11TextHighlightBoldTajawal()
                                .copyWith(
                                  color: isSubscribed
                                      ? ColorPalette.teal200
                                      : canSubscribe
                                      ? ColorPalette.orange300
                                      : ColorPalette.error,
                                ),
                          ),
                        ),
                      ],
                    ),
                    verticalSpace(2),
                    Text(
                      student.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.font12TextMutedRegularTajawal(),
                    ),
                    verticalSpace(4),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 4.h,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          gradeLabel,
                          style: AppTextStyle.font11TextMutedRegularTajawal(),
                        ),
                        Text(
                          student.statusLabel,
                          style: AppTextStyle.font11TextHighlightBoldTajawal()
                              .copyWith(color: statusColor),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
