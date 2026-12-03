import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamStatusCard extends StatelessWidget {
  const ExamStatusCard({
    super.key,
    required this.exam,
    this.runningAttemptsCount = 0,
  });

  final ExamModel exam;
  final int runningAttemptsCount;

  @override
  Widget build(BuildContext context) {
    final Color statusColor = exam.isPublished
        ? ColorPalette.accent
        : ColorPalette.textMuted;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: ColorPalette.panelGlass,
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'حالة الامتحان',
            style: AppTextStyle.font16TextSecondaryBoldTajawal(),
          ),
          verticalSpace(10),
          Row(
            children: [
              Container(
                width: 9.r,
                height: 9.r,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              horizontalSpace(8),
              Text(
                exam.statusLabel,
                style: AppTextStyle.font18TextLightBoldTajawal().copyWith(
                  color: statusColor,
                ),
              ),
            ],
          ),
          if (runningAttemptsCount > 0) ...[
            verticalSpace(8),
            Text(
              'هناك محاولة جارية الآن. لا يمكن حذف الامتحان حتى تنتهي.',
              style: AppTextStyle.font12TextMutedRegularTajawal(),
            ),
          ],
        ],
      ),
    );
  }
}
