import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonQuizQuestionsFailureState extends StatelessWidget {
  const LessonQuizQuestionsFailureState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppNoticeCard(
      title: 'تعذّر تحميل الأسئلة',
      message: message,
      icon: Icons.cloud_off_rounded,
      footer: CustomButton(
        text: 'إعادة المحاولة',
        onPressed: onRetry,
        height: 48.h,
        background: ColorPalette.accent,
        foreground: ColorPalette.textPrimary,
        borderRadius: 24.r,
        textStyle: AppTextStyle.font14TextPrimaryBoldTajawal(),
      ),
    );
  }
}