import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseSubscribersSearchFailureState extends StatelessWidget {
  const CourseSubscribersSearchFailureState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppNoticeCard(
      title: 'تعذّر تحميل الطلاب',
      message: message,
      footer: CustomButton(
        text: 'إعادة المحاولة',
        onPressed: onRetry,
        height: 44.h,
        background: ColorPalette.accent,
        foreground: ColorPalette.textPrimary,
        borderRadius: 22.r,
        textStyle: AppTextStyle.font13TextLightSemiBoldTajawal().copyWith(
          color: ColorPalette.textPrimary,
        ),
      ),
    );
  }
}
