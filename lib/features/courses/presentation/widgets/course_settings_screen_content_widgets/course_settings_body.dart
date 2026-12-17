import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseSettingsBody extends StatelessWidget {
  const CourseSettingsBody({
    super.key,
    required this.displayName,
    required this.gradeLabel,
    required this.accessLabel,
    required this.publishLabel,
    required this.isPublished,
    required this.hasChanges,
    required this.isSaving,
    required this.onEditData,
    required this.onPickGrade,
    required this.onPickAccess,
    required this.onTogglePublish,
    required this.onSave,
    required this.onNoChanges,
  });

  final String displayName;
  final String gradeLabel;
  final String accessLabel;
  final String publishLabel;
  final bool isPublished;
  final bool hasChanges;
  final bool isSaving;
  final VoidCallback onEditData;
  final VoidCallback onPickGrade;
  final VoidCallback onPickAccess;
  final VoidCallback onTogglePublish;
  final VoidCallback onSave;
  final VoidCallback onNoChanges;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          displayName,
          textAlign: TextAlign.center,
          style: AppTextStyle.font20TextLightBoldTajawal(),
        ),
        verticalSpace(18),
        AppActionTile(
          title: 'البيانات الأساسية',
          subtitle: 'الاسم، الوصف والغلاف',
          icon: Icons.person_outline_rounded,
          onTap: onEditData,
        ),
        verticalSpace(10),
        AppActionTile(
          title: 'الصف الدراسي',
          subtitle: gradeLabel,
          icon: Icons.school_outlined,
          onTap: onPickGrade,
        ),
        verticalSpace(10),
        AppActionTile(
          title: 'نوع الكورس والتفعيل',
          subtitle: accessLabel,
          icon: Icons.lock_outline_rounded,
          onTap: onPickAccess,
        ),
        verticalSpace(10),
        AppActionTile(
          title: 'حالة النشر',
          subtitle: publishLabel,
          icon: Icons.publish_outlined,
          isSelected: isPublished,
          onTap: onTogglePublish,
        ),
        verticalSpace(18),
        CustomButton(
          text: 'حفظ التغييرات',
          onPressed: hasChanges ? onSave : onNoChanges,
          isLoading: isSaving,
          height: 52.h,
          background: hasChanges ? ColorPalette.accent : ColorPalette.fieldFill,
          foreground: hasChanges
              ? ColorPalette.textPrimary
              : ColorPalette.textMuted,
          borderColor: hasChanges ? null : ColorPalette.fieldBorder,
          borderRadius: 24.r,
          textStyle: AppTextStyle.font16TextPrimaryBoldTajawal().copyWith(
            color: hasChanges
                ? ColorPalette.textPrimary
                : ColorPalette.textMuted,
          ),
        ),

        verticalSpace(10),
        const AppInfoCard(
          text: 'التغييرات تُحفظ فقط عند الضغط على حفظ التغييرات. عند الخروج قبل الحفظ ستُطلب منك إعادة الحفظ أو تجاهل التعديلات.',
          color: ColorPalette.panelGlass,
        ),
      ],
    );
  }
}
