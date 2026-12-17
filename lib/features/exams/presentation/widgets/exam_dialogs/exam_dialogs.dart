import 'dart:io';

import 'package:bta3_physia_admin/core/helper/app_validator.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_dialog.dart';
import 'package:bta3_physia_admin/features/exams/domain/entities/exam_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

const int _maxExamImageBytes = 5 * 1024 * 1024;

enum ExamUnsavedAction { save, discard, resume }

enum ExamImageErrorAction { retry, chooseAnother }

class ExamImageAttachment {
  const ExamImageAttachment({
    required this.path,
    required this.name,
    required this.sizeBytes,
  });

  final String path;
  final String name;
  final int sizeBytes;

  String get extension => AppValidator.fileExtensionOf(name).toUpperCase();

  String get sizeLabel => AppValidator.formatFileSize(sizeBytes);
}

Future<bool> showExamCloseConfirmDialog(
  BuildContext context, {
  required String examTitle,
}) async {
  final bool? result = await CustomDialog.showConfirm(
    context,
    title: 'إنهاء الامتحان؟',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          examTitle,
          textAlign: TextAlign.center,
          style: AppTextStyle.font18TextLightBoldTajawal(),
        ),
        verticalSpace(10),
        const AppInfoCard(
          title: 'لن تُقبل محاولات جديدة',
          text: 'يمكن للطلاب الذين بدأوا محاولاتهم إنهاؤها، وستصبح النتائج متاحة بعد الإنهاء. لا يمكن إعادة نشر الامتحان بعد إنهائه.',
          color: ColorPalette.panelGlass,
        ),
      ],
    ),
    primaryText: 'تأكيد إنهاء الامتحان',
    secondaryText: 'الاحتفاظ بالامتحان منشورًا',
  );

  return result ?? false;
}

Future<bool> showExamPublishConfirmDialog(
  BuildContext context, {
  required String examTitle,
}) async {
  final bool? result = await CustomDialog.showConfirm(
    context,
    title: 'تأكيد نشر الامتحان',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          examTitle,
          textAlign: TextAlign.center,
          style: AppTextStyle.font18TextLightBoldTajawal(),
        ),
        verticalSpace(10),
        const AppInfoCard(
          title: 'الامتحان متاح لصفه',
          text: 'كل طالب محاولة واحدة، ويمكن تعديل المحتوى حتى تبدأ أول محاولة فقط.',
          color: ColorPalette.panelGlass,
        ),
      ],
    ),
    primaryText: 'تأكيد النشر',
    secondaryText: 'العودة للمراجعة',
  );

  return result ?? false;
}

Future<bool> showExamUnpublishConfirmDialog(
  BuildContext context, {
  required String examTitle,
}) async {
  final bool? result = await CustomDialog.showConfirm(
    context,
    title: 'إلغاء نشر الامتحان؟',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          examTitle,
          textAlign: TextAlign.center,
          style: AppTextStyle.font18TextLightBoldTajawal(),
        ),
        verticalSpace(10),
        const AppInfoCard(
          title: 'المحتوى محفوظ',
          text:
              'لن تُحذف الأسئلة أو المحاولات، ويمكن إعادة نشر الامتحان لاحقًا.',
          color: ColorPalette.panelGlass,
        ),
      ],
    ),
    primaryText: 'تأكيد إلغاء النشر',
    secondaryText: 'الاحتفاظ بالامتحان منشورًا',
  );

  return result ?? false;
}

Future<bool> showExamDeleteConfirmDialog(
  BuildContext context, {
  required String examTitle,
}) async {
  final bool? result = await CustomDialog.showConfirm(
    context,
    title: 'حذف الامتحان ونتائجه؟',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          examTitle,
          textAlign: TextAlign.center,
          style: AppTextStyle.font18TextLightBoldTajawal(),
        ),
        verticalSpace(10),
        const AppInfoCard(
          title: 'سيُحذف الامتحان بالكامل',
          text: 'يشمل حذف الأسئلة والصور ومحاولات الطلاب ونتائجهم. لا يمكن استعادة النتائج بعد الحذف.',
          color: ColorPalette.panelGlass,
        ),
      ],
    ),
    primaryText: 'تأكيد حذف الامتحان والنتائج',
    secondaryText: 'رجوع بدون حذف',
  );

  return result ?? false;
}

Future<void> showExamDeleteBlockedDialog(BuildContext context) {
  return CustomDialog.showNotice(
    context,
    title: 'لا يمكن حذف الامتحان الآن',
    subtitle: 'يمكنك إعادة المحاولة',
    body: const AppInfoCard(
      title: 'أغلق الدخول وانتظر انتهاء المحاولات',
      text: 'لا يمكن حذف الامتحان أثناء استقبال الطلاب أو أثناء وجود محاولة لم تنتهِ.',
      color: ColorPalette.panelGlass,
    ),
    buttonText: 'إدارة حالة الامتحان',
  );
}

Future<void> showExamEditBlockedDialog(BuildContext context) {
  return CustomDialog.showNotice(
    context,
    title: 'التعديل ممنوع بعد بدء المحاولات',
    subtitle: 'يمكنك إعادة المحاولة',
    body: const AppInfoCard(
      title: 'المحتوى والدرجات والمدة مثبتة',
      text: 'لا يمكن تعديلها بعد أول محاولة. أنشئ امتحانًا جديدًا أو انسخ المحتوى المعدل.',
      color: ColorPalette.panelGlass,
    ),
    buttonText: 'العودة لإدارة الامتحان',
  );
}

Future<void> showExamValidationDialog(BuildContext context) {
  return CustomDialog.showNotice(
    context,
    title: 'أكمل بيانات الامتحان',
    subtitle: 'يمكنك إعادة المحاولة',
    body: const AppInfoCard(
      title: 'الاسم والأسئلة مطلوبة',
      text: 'أضف اسمًا، حدد الصف والمدة، وأكمل سؤالًا واحدًا على الأقل قبل النشر.',
      color: ColorPalette.panelGlass,
    ),
    buttonText: 'استكمال الامتحان',
  );
}

Future<void> showExamSaveErrorDialog(BuildContext context, {String? message}) {
  return CustomDialog.showNotice(
    context,
    title: 'تعذّر حفظ البيانات',
    subtitle: 'يمكنك إعادة المحاولة',
    body: AppInfoCard(
      title: 'تعذّر حفظ الامتحان',
      text:
          message ??
          'بقيت بيانات الامتحان في النموذج. تحقق من الاتصال ثم حاول مرة أخرى.',
      color: ColorPalette.panelGlass,
    ),
    buttonText: 'إعادة المحاولة',
  );
}

Future<ExamUnsavedAction?> showExamUnsavedChangesDialog(BuildContext context) {
  return showDialog<ExamUnsavedAction>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (BuildContext dialogContext) => CustomDialog(
      title: 'تغييرات غير محفوظة',
      subtitle: 'راجع البيانات قبل المتابعة',
      body: const AppInfoCard(
        title: 'متابعة التحرير تحفظ ما كتبته',
        text: 'يمكنك العودة للنموذج دون فقدان التعديلات الحالية.',
        color: ColorPalette.panelGlass,
      ),
      primaryButtonText: 'حفظ التغييرات',
      secondaryButtonText: 'تجاهل التغييرات',
      tertiaryButtonText: 'متابعة التحرير',
      onPrimaryPressed: () =>
          Navigator.of(dialogContext).pop(ExamUnsavedAction.save),
      onSecondaryPressed: () =>
          Navigator.of(dialogContext).pop(ExamUnsavedAction.discard),
      onTertiaryPressed: () =>
          Navigator.of(dialogContext).pop(ExamUnsavedAction.resume),
    ),
  );
}

Future<String?> showExamGradeDialog(
  BuildContext context, {
  required List<GradeEntity> grades,
  String? selectedGradeId,
  bool allowAll = false,
}) {
  return showDialog<String>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (BuildContext dialogContext) {
      return CustomDialog(
        title: allowAll ? 'تصفية حسب الصف' : 'صف الامتحان',
        subtitle: 'راجع البيانات قبل المتابعة',
        showPrimaryButton: false,
        showSecondaryButton: false,
        maxHeightFactor: 0.86,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (allowAll) ...[
              AppActionTile(
                icon: Icons.apps_rounded,
                title: 'كل الصفوف',
                subtitle: 'عرض امتحانات جميع الصفوف',
                isSelected: selectedGradeId == null || selectedGradeId.isEmpty,
                onTap: () => Navigator.of(dialogContext).pop(''),
              ),
              verticalSpace(10),
            ],
            if (grades.isEmpty)
              const AppNoticeCard(
                title: 'لا توجد صفوف مفعّلة',
                message: 'فعّل صفًا دراسيًا أولًا ثم أعد المحاولة.',
                icon: Icons.school_outlined,
              )
            else ...[
              Text(
                'اختر الصف الدراسي',
                style: AppTextStyle.font16TextLightBoldTajawal(),
              ),
              verticalSpace(12),
              for (int index = 0; index < grades.length; index++) ...[
                if (index > 0) verticalSpace(10),
                AppActionTile(
                  icon: Icons.school_outlined,
                  title: grades[index].name,
                  subtitle: grades[index].isActive
                      ? 'اختيار الصف'
                      : 'صف غير مفعّل',
                  isSelected: grades[index].gradeId == selectedGradeId,
                  onTap: () =>
                      Navigator.of(dialogContext).pop(grades[index].gradeId),
                ),
              ],
            ],
          ],
        ),
      );
    },
  );
}

enum ExamStatusFilterChoice { all, unpublished, published, ended }

Future<ExamStatusFilterChoice?> showExamStatusFilterDialog(
  BuildContext context, {
  ExamStatus? selectedStatus,
}) {
  final List<(ExamStatusFilterChoice, String, String)> options = [
    (ExamStatusFilterChoice.all, 'كل الحالات', 'عرض كل الامتحانات'),
    (
      ExamStatusFilterChoice.unpublished,
      'غير منشور',
      'الامتحانات التي لم تُنشر بعد',
    ),
    (ExamStatusFilterChoice.published, 'منشور', 'الامتحانات المتاحة للطلاب'),
    (ExamStatusFilterChoice.ended, 'منتهي', 'الامتحانات التي أُغلقت'),
  ];

  return showDialog<ExamStatusFilterChoice>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (BuildContext dialogContext) {
      return CustomDialog(
        title: 'تصفية حسب الحالة',
        subtitle: 'راجع البيانات قبل المتابعة',
        showPrimaryButton: false,
        showSecondaryButton: false,
        maxHeightFactor: 0.86,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int index = 0; index < options.length; index++) ...[
              if (index > 0) verticalSpace(10),
              AppActionTile(
                icon: _statusFilterIcon(options[index].$1),
                title: options[index].$2,
                subtitle: options[index].$3,
                isSelected: _choiceMatchesStatus(
                  options[index].$1,
                  selectedStatus,
                ),
                onTap: () => Navigator.of(dialogContext).pop(options[index].$1),
              ),
            ],
          ],
        ),
      );
    },
  );
}

bool _choiceMatchesStatus(ExamStatusFilterChoice choice, ExamStatus? status) {
  return switch (choice) {
    ExamStatusFilterChoice.all => status == null,
    ExamStatusFilterChoice.unpublished => status == ExamStatus.unpublished,
    ExamStatusFilterChoice.published => status == ExamStatus.published,
    ExamStatusFilterChoice.ended => status == ExamStatus.ended,
  };
}

IconData _statusFilterIcon(ExamStatusFilterChoice choice) {
  return switch (choice) {
    ExamStatusFilterChoice.all => Icons.apps_rounded,
    ExamStatusFilterChoice.unpublished => Icons.visibility_off_outlined,
    ExamStatusFilterChoice.published => Icons.check_circle_outline_rounded,
    ExamStatusFilterChoice.ended => Icons.lock_outline_rounded,
  };
}

Future<bool> showExamQuestionDeleteDialog(BuildContext context) async {
  final bool? result = await CustomDialog.showConfirm(
    context,
    title: 'حذف السؤال؟',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: const AppInfoCard(
      title: 'حذف السؤال وصورته',
      text: 'ستبقى بقية أسئلة هذا الامتحان كما هي.',
      color: ColorPalette.panelGlass,
    ),
    primaryText: 'تأكيد حذف السؤال',
    secondaryText: 'الاحتفاظ بالسؤال',
  );

  return result ?? false;
}

Future<void> showExamQuestionValidationDialog(BuildContext context) {
  return CustomDialog.showNotice(
    context,
    title: 'أكمل بيانات السؤال',
    subtitle: 'يمكنك إعادة المحاولة',
    body: const AppInfoCard(
      title: 'السؤال غير مكتمل',
      text:
          'أضف نصًا أو صورة و ٤ اختيارات نصية وإجابة صحيحة واحدة ودرجة موجودة.',
      color: ColorPalette.panelGlass,
    ),
    buttonText: 'العودة للسؤال',
  );
}

Future<ExamUnsavedAction?> showExamQuestionUnsavedChangesDialog(
  BuildContext context,
) {
  return showDialog<ExamUnsavedAction>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (BuildContext dialogContext) => CustomDialog(
      title: 'تغييرات غير محفوظة',
      subtitle: 'راجع البيانات قبل المتابعة',
      body: const AppInfoCard(
        title: 'بقية أسئلة الامتحان محفوظة',
        text: 'يمكنك حفظ السؤال أو تجاهله أو متابعة تحريره.',
        color: ColorPalette.panelGlass,
      ),
      primaryButtonText: 'حفظ السؤال',
      secondaryButtonText: 'تجاهل التغييرات',
      tertiaryButtonText: 'متابعة التحرير',
      onPrimaryPressed: () =>
          Navigator.of(dialogContext).pop(ExamUnsavedAction.save),
      onSecondaryPressed: () =>
          Navigator.of(dialogContext).pop(ExamUnsavedAction.discard),
      onTertiaryPressed: () =>
          Navigator.of(dialogContext).pop(ExamUnsavedAction.resume),
    ),
  );
}

Future<bool> showExamQuestionImageRemoveDialog(BuildContext context) async {
  final bool? result = await CustomDialog.showConfirm(
    context,
    title: 'حذف صورة السؤال؟',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: const AppInfoCard(
      title: 'إذا حُذفت الصورة سيبقى السؤال',
      text: 'أضف نصًا أو صورة بديلة قبل حفظ السؤال.',
      color: ColorPalette.panelGlass,
    ),
    primaryText: 'حذف الصورة',
    secondaryText: 'الاحتفاظ بالصورة',
  );

  return result ?? false;
}

Future<ExamImageAttachment?> showExamQuestionImagePicker(
  BuildContext context,
) async {
  while (true) {
    XFile? pickedFile;

    try {
      pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );
    } catch (_) {
      if (!context.mounted) return null;

      final ExamImageErrorAction? action = await _showImageUploadErrorDialog(
        context,
      );

      if (action == null) return null;

      continue;
    }

    if (pickedFile == null || !context.mounted) return null;

    if (!AppValidator.isSupportedImageFile(pickedFile.name)) {
      final bool retry = await _showInvalidImageDialog(context);

      if (!retry) return null;

      continue;
    }

    final int sizeBytes;

    try {
      sizeBytes = await File(pickedFile.path).length();
    } catch (_) {
      if (!context.mounted) return null;

      final ExamImageErrorAction? action = await _showImageUploadErrorDialog(
        context,
      );

      if (action == null) return null;

      continue;
    }

    if (!context.mounted) return null;

    if (sizeBytes > _maxExamImageBytes) {
      final bool retry = await _showInvalidImageDialog(context);

      if (!retry) return null;

      continue;
    }

    final bool? confirmed = await CustomDialog.showConfirm(
      context,
      title: 'رفع صورة السؤال',
      subtitle: 'راجع البيانات قبل المتابعة',
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18.r),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.file(
                File(pickedFile.path),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(
                  color: ColorPalette.panelGlass,
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: ColorPalette.teal200,
                    size: 36.r,
                  ),
                ),
              ),
            ),
          ),
          verticalSpace(10),
          Text(
            pickedFile.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyle.font14TextLightBoldTajawal(),
          ),
          verticalSpace(2),
          Text(
            '${AppValidator.fileExtensionOf(pickedFile.name).toUpperCase()} · '
            '${AppValidator.formatFileSize(sizeBytes)}',
            textAlign: TextAlign.center,
            style: AppTextStyle.font13TextMutedRegularTajawal(),
          ),
          verticalSpace(12),
          const AppInfoCard(
            title: 'الصورة كاملة دون قص',
            text: 'استخدم صورة واضحة يمكن للطالب قراءة تفاصيلها.',
            color: ColorPalette.panelGlass,
          ),
        ],
      ),
      primaryText: 'اختيار الصورة',
      secondaryText: 'إلغاء',
    );

    if (confirmed != true) return null;

    return ExamImageAttachment(
      path: pickedFile.path,
      name: pickedFile.name,
      sizeBytes: sizeBytes,
    );
  }
}

Future<bool> _showInvalidImageDialog(BuildContext context) async {
  final bool? result = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (BuildContext dialogContext) => CustomDialog(
      title: 'الصورة غير مدعومة',
      subtitle: 'يمكنك إعادة المحاولة',
      body: const AppInfoCard(
        title: 'فقط JPG أو PNG',
        text: 'حجم الصورة يجب ألا يزيد عن ٥ ميجابايت.',
        color: ColorPalette.panelGlass,
      ),
      primaryButtonText: 'اختيار صورة أخرى',
      showSecondaryButton: false,
      onPrimaryPressed: () => Navigator.of(dialogContext).pop(true),
    ),
  );

  return result ?? false;
}

Future<ExamImageErrorAction?> _showImageUploadErrorDialog(
  BuildContext context,
) {
  return showDialog<ExamImageErrorAction>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (BuildContext dialogContext) => CustomDialog(
      title: 'تعذّر رفع الصورة',
      subtitle: 'يمكنك إعادة المحاولة',
      body: const AppInfoCard(
        title: 'أعد المحاولة',
        text:
            'يبقى النص والاختيارات محفوظين في النموذج أثناء إعادة رفع الصورة.',
        color: ColorPalette.panelGlass,
      ),
      primaryButtonText: 'إعادة الرفع',
      secondaryButtonText: 'اختيار صورة أخرى',
      onPrimaryPressed: () =>
          Navigator.of(dialogContext).pop(ExamImageErrorAction.retry),
      onSecondaryPressed: () =>
          Navigator.of(dialogContext).pop(ExamImageErrorAction.chooseAnother),
    ),
  );
}
