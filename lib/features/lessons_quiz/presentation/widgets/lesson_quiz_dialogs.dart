import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_dialog.dart';
import 'package:flutter/material.dart';

enum LessonQuizUnsavedAction { save, discard, resume }

Future<void> showLessonQuizValidationDialog(BuildContext context) {
  return _showNotice(
    context,
    title: 'أكمل بيانات الامتحان',
    infoTitle: 'راجع بيانات التدريب',
    infoText: 'أضف اسم التدريب وسؤالًا واحدًا على الأقل. كل سؤال يحتاج أربعة اختيارات وإجابة صحيحة.',
    buttonText: 'العودة لإعدادات التدريب',
  );
}

Future<bool> showLessonQuizRemoveDialog(BuildContext context) async {
  final bool? result = await CustomDialog.showDelete(
    context,
    title: 'إزالة تدريب الحصة؟',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: const AppInfoCard(
      title: 'لن تتأثر بقية بيانات الحصة',
      text: 'إزالة التدريب لا تحذف الفيديو أو المذكرة. تُحذف الأسئلة والدرجات المرتبطة بالتدريب فقط.',
      color: ColorPalette.panelGlass,
    ),
    primaryText: 'إزالة التدريب وأسئلته',
    secondaryText: 'الاحتفاظ بالتدريب',
  );

  return result ?? false;
}

Future<bool> showLessonQuizQuestionDeleteDialog(BuildContext context) async {
  final bool? result = await CustomDialog.showDelete(
    context,
    title: 'حذف سؤال التدريب؟',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: const AppInfoCard(
      title: 'سيُحذف السؤال وصورته',
      text:
          'يُعاد حساب عدد الأسئلة ودرجة التدريب. بقية أسئلة الحصة تظل محفوظة.',
      color: ColorPalette.panelGlass,
    ),
    primaryText: 'تأكيد حذف السؤال',
    secondaryText: 'الاحتفاظ بالسؤال',
  );

  return result ?? false;
}

Future<bool> showLessonQuizQuestionImageRemoveDialog(
  BuildContext context,
) async {
  final bool? result = await CustomDialog.showConfirm(
    context,
    title: 'حذف صورة السؤال؟',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: const AppInfoCard(
      title: 'حذف صورة السؤال',
      text: 'سيبقى نص السؤال والاختيارات محفوظين.',
      color: ColorPalette.panelGlass,
    ),
    primaryText: 'تأكيد حذف الصورة',
    secondaryText: 'إلغاء',
  );

  return result ?? false;
}

Future<void> showLessonQuizQuestionImageErrorDialog(BuildContext context) {
  return _showNotice(
    context,
    title: 'تعذّر رفع صورة السؤال',
    infoTitle: 'تعذّر رفع صورة السؤال',
    infoText: 'احتفظنا بالنص والاختيارات. تحقق من الصورة ثم حاول مرة أخرى.',
    buttonText: 'إعادة المحاولة',
  );
}

Future<LessonQuizUnsavedAction?> showLessonQuizUnsavedChangesDialog(
  BuildContext context,
) {
  return showDialog<LessonQuizUnsavedAction>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (BuildContext dialogContext) => CustomDialog(
      title: 'تغييرات غير محفوظة',
      subtitle: 'راجع البيانات قبل المتابعة',
      body: const AppInfoCard(
        title: 'احفظ التغييرات أولًا',
        text: 'إذا غادرت الآن، ستُفقد التغييرات التي لم تحفظها في تدريب الحصة.',
        color: ColorPalette.panelGlass,
      ),
      primaryButtonText: 'حفظ التغييرات',
      secondaryButtonText: 'تجاهل التغييرات',
      tertiaryButtonText: 'متابعة التحرير',
      onPrimaryPressed: () =>
          Navigator.of(dialogContext).pop(LessonQuizUnsavedAction.save),
      onSecondaryPressed: () =>
          Navigator.of(dialogContext).pop(LessonQuizUnsavedAction.discard),
      onTertiaryPressed: () =>
          Navigator.of(dialogContext).pop(LessonQuizUnsavedAction.resume),
    ),
  );
}

Future<void> _showNotice(
  BuildContext context, {
  required String title,
  required String infoTitle,
  required String infoText,
  required String buttonText,
}) {
  return CustomDialog.showNotice(
    context,
    title: title,
    subtitle: 'يمكنك إعادة المحاولة',
    body: AppInfoCard(
      title: infoTitle,
      text: infoText,
      color: ColorPalette.panelGlass,
    ),
    buttonText: buttonText,
  );
}
