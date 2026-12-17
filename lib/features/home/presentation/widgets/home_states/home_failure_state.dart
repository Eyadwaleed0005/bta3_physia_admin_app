import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_states/home_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeFailureState extends StatelessWidget {
  const HomeFailureState({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return HomeEmptyState(
      title: title,
      message: message,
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
