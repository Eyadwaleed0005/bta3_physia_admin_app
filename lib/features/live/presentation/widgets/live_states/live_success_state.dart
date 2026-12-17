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
    required this.live,
    required this.gradeName,
    required this.onEnd,
  });

  final LiveSessionEntity live;
  final String gradeName;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        verticalSpace(16),
        LiveStreamCard(live: live, gradeName: gradeName),
        verticalSpace(16),
        CustomButton(
          text: 'إنهاء البث',
          onPressed: onEnd,
          height: 50.h,
          background: ColorPalette.accent,
          foreground: ColorPalette.textPrimary,
          borderRadius: 24.r,
          textStyle: AppTextStyle.font15TextPrimaryBoldTajawal(),
        ),
        verticalSpace(16),
        AppInfoCard(
          color: ColorPalette.panelGlass,
          title: 'بث واحد فقط',
          text: 'أنهِ البث الحالي قبل إنشاء بث جديد لصف آخر.',
          titleStyle: AppTextStyle.font16TextSecondaryBoldTajawal(),
        ),
      ],
    );
  }
}
