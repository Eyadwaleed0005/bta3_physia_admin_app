import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/features/live/domain/entities/live_session_entity.dart';
import 'package:bta3_physia_admin/features/live/presentation/widgets/live_screen_content_widgets/live_stream_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LiveSuccessState extends StatelessWidget {
  const LiveSuccessState({
    super.key,
    required this.liveSessions,
    required this.gradeNameOf,
    required this.isDeletingGrade,
    required this.onEnd,
    required this.onCreate,
  });

  final List<LiveSessionEntity> liveSessions;
  final String Function(String gradeId) gradeNameOf;
  final bool Function(String gradeId) isDeletingGrade;
  final ValueChanged<String> onEnd;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        verticalSpace(16),
        for (int index = 0; index < liveSessions.length; index++) ...[
          if (index > 0) verticalSpace(16),
          LiveStreamCard(
            live: liveSessions[index],
            gradeName: gradeNameOf(liveSessions[index].gradeId),
          ),
          verticalSpace(12),
          CustomButton(
            text: 'إنهاء البث',
            onPressed: isDeletingGrade(liveSessions[index].gradeId)
                ? null
                : () => onEnd(liveSessions[index].gradeId),
            isLoading: isDeletingGrade(liveSessions[index].gradeId),
            height: 50.h,
            background: ColorPalette.accent,
            foreground: ColorPalette.textPrimary,
            borderRadius: 24.r,
            textStyle: AppTextStyle.font15TextPrimaryBoldTajawal(),
          ),
        ],
        verticalSpace(16),
        CustomButton(
          text: 'إنشاء بث لصف آخر',
          onPressed: onCreate,
          height: 52.h,
          background: ColorPalette.accent,
          foreground: ColorPalette.textPrimary,
          borderRadius: 24.r,
          textStyle: AppTextStyle.font15TextPrimaryBoldTajawal(),
          prefixIcon: Icon(
            Icons.add_rounded,
            size: 20.r,
            color: ColorPalette.textPrimary,
          ),
        ),
        verticalSpace(16),
        AppInfoCard(
          color: ColorPalette.panelGlass,
          title: 'بث لكل صف',
          text: 'يمكن تشغيل بث واحد لكل صف دراسي، ويمكن تشغيل بث لصف آخر '
              'في نفس الوقت.',
          titleStyle: AppTextStyle.font16TextSecondaryBoldTajawal(),
        ),
      ],
    );
  }
}
