import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_manage_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamsManageFailureState extends StatelessWidget {
  const ExamsManageFailureState({super.key, required this.cubit});

  final ExamManageCubit cubit;

  @override
  Widget build(BuildContext context) {
    return AppNoticeCard(
      title: 'تعذّر تحميل الامتحان',
      message:
          cubit.state.errorMessage ??
          'تحقق من الاتصال وأعد المحاولة للوصول إلى بيانات الامتحان.',
      icon: Icons.cloud_off_rounded,
      footer: CustomButton(
        text: 'إعادة المحاولة',
        onPressed: cubit.retry,
        height: 48.h,
        background: ColorPalette.accent,
        foreground: ColorPalette.textPrimary,
        borderRadius: 24.r,
        textStyle: AppTextStyle.font14TextPrimaryBoldTajawal(),
      ),
    );
  }
}
