import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AnswerOptionChip extends StatelessWidget {
  const AnswerOptionChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(14.r);

    return Material(
      color: isSelected ? ColorPalette.accent : ColorPalette.fieldFill,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          height: 50.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: isSelected
                  ? ColorPalette.accent
                  : ColorPalette.fieldBorder,
              width: 1.w,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyle.font16TextLightBoldTajawal().copyWith(
              color: isSelected
                  ? ColorPalette.textPrimary
                  : ColorPalette.textLight,
            ),
          ),
        ),
      ),
    );
  }
}
