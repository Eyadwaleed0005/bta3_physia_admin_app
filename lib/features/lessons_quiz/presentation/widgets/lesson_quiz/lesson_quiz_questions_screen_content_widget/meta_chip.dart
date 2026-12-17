import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MetaChip extends StatelessWidget {
  const MetaChip({
    super.key,
    required this.label,
    this.highlighted = false,
    this.icon,
  });

  final String label;
  final bool highlighted;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: highlighted
            ? ColorPalette.accent.withValues(alpha: 0.14)
            : ColorPalette.panelGlass,
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(
          color: highlighted
              ? ColorPalette.accent.withValues(alpha: 0.5)
              : ColorPalette.fieldBorder,
          width: 1.w,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12.r, color: ColorPalette.textSecondary),
            horizontalSpace(3),
          ],
          Text(
            label,
            style: highlighted
                ? AppTextStyle.font11TextHighlightBoldTajawal()
                : AppTextStyle.font11TextMutedRegularTajawal(),
          ),
        ],
      ),
    );
  }
}
