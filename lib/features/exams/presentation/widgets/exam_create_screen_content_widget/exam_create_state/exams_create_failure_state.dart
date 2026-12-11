import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamsCreateFailureState extends StatelessWidget {
  const ExamsCreateFailureState({
    super.key,
    required this.message,
    required this.onRetry,
    this.title = 'إنشاء امتحان',
    this.subtitle = 'بيانات الامتحان وأسئلته',
    this.noticeTitle = 'تعذّر تحميل الامتحان',
  });

  final String message;
  final VoidCallback onRetry;
  final String title;
  final String subtitle;
  final String noticeTitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          child: CustomScreenHeader(
            title: title,
            subtitle: subtitle,
            onBack: () => Navigator.of(context).pop(),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 28.h),
            child: Padding(
              padding: EdgeInsets.only(top: 56),
              child: AppNoticeCard(
                title: noticeTitle,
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
              ),
            ),
          ),
        ),
      ],
    );
  }
}
