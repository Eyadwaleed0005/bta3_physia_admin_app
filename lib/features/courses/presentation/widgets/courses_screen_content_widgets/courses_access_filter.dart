import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseAccessFilter extends StatelessWidget {
  const CourseAccessFilter({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final CourseListFilter selected;
  final ValueChanged<CourseListFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _AccessFilterItem(
            label: 'مدفوعة',
            isSelected: selected == CourseListFilter.paid,
            onTap: () => onSelected(CourseListFilter.paid),
          ),
        ),
        horizontalSpace(12),
        Expanded(
          child: _AccessFilterItem(
            label: 'مجانية',
            isSelected: selected == CourseListFilter.free,
            onTap: () => onSelected(CourseListFilter.free),
          ),
        ),
      ],
    );
  }
}

class _AccessFilterItem extends StatelessWidget {
  const _AccessFilterItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(16.r);

    return Material(
      color: ColorPalette.fieldFill,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          height: 46.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? ColorPalette.panelGlass
                : ColorPalette.fieldFill,
            borderRadius: radius,
            border: Border.all(color: ColorPalette.fieldBorder, width: 1.w),
          ),
          child: Text(
            label,
            style: AppTextStyle.font15TextLightBoldTajawal().copyWith(
              color: isSelected ? ColorPalette.accent : ColorPalette.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
