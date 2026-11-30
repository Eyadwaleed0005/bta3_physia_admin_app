import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_draft.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseSettingsBody extends StatelessWidget {
  const CourseSettingsBody({
    super.key,
    required this.draft,
    required this.hasChanges,
    required this.onEditData,
    required this.onPickGrade,
    required this.onPickAccess,
    required this.onSave,
    required this.onNoChanges,
    required this.onDelete,
  });

  final CourseDraft draft;
  final bool hasChanges;
  final VoidCallback onEditData;
  final VoidCallback onPickGrade;
  final VoidCallback onPickAccess;
  final VoidCallback onSave;
  final VoidCallback onNoChanges;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          draft.title.trim().isEmpty ? 'كورس جديد' : draft.title,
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
          subtitle: draft.gradeLabel,
          icon: Icons.school_outlined,
          onTap: onPickGrade,
        ),
        verticalSpace(10),
        AppActionTile(
          title: 'نوع الكورس والتفعيل',
          subtitle: draft.accessLabel,
          icon: Icons.lock_outline_rounded,
          onTap: onPickAccess,
        ),
        verticalSpace(18),
        CustomButton(
          text: 'حفظ التغييرات',
          onPressed: hasChanges ? onSave : onNoChanges,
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
        AppActionTile(
          title: 'حذف الكورس',
          subtitle: 'حذف المحتوى والتفعيلات التابعة له',
          icon: Icons.delete_outline_rounded,
          onTap: onDelete,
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
