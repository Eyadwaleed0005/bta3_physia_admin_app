import 'dart:io';

import 'package:bta3_physia_admin/core/helper/file_helper.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_dialog.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

const int _maxAttachmentBytes = 24 * 1024 * 1024;

enum LessonImageTarget { lessonCover, questionImage }

enum LessonMemoAction { replace, remove }

enum LessonUnsavedAction { save, discard, resume }

enum LessonExamUnsavedAction { save, discard, resume }

class LessonAttachment {
  const LessonAttachment({
    required this.path,
    required this.name,
    required this.sizeBytes,
  });

  final String path;
  final String name;
  final int sizeBytes;

  String get extension => fileExtensionOf(name).toUpperCase();

  String get sizeLabel => formatFileSize(sizeBytes);
}

Future<bool> showLessonPublishConfirmDialog(
  BuildContext context, {
  required String lessonTitle,
}) async {
  final bool? result = await CustomDialog.showConfirm(
    context,
    title: 'تأكيد نشر المحتوى',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          lessonTitle,
          textAlign: TextAlign.center,
          style: AppTextStyle.font18TextLightBoldTajawal(),
        ),
        verticalSpace(10),
        const AppInfoCard(
          title: 'الحصة تتبع إتاحة الكورس',
          text: 'سيتمكن الطلاب من مشاهدة الحصة ومرافقاتها حسب إتاحة الكورس بعد نشره.',
          color: ColorPalette.panelGlass,
        ),
      ],
    ),
    primaryText: 'تأكيد نشر الحصة',
    secondaryText: 'العودة للمراجعة',
  );

  return result ?? false;
}

Future<bool> showLessonUnpublishConfirmDialog(BuildContext context) async {
  final bool? result = await CustomDialog.showConfirm(
    context,
    title: 'إلغاء نشر الحصة؟',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: const AppInfoCard(
      title: 'المحتوى محفوظ',
      text: 'لن تُحذف الحصة أو ملفاتها أو تدريباتها، ويمكن إعادة نشرها في أي وقت.',
      color: ColorPalette.panelGlass,
    ),
    primaryText: 'تأكيد إلغاء النشر',
    secondaryText: 'الاحتفاظ بالحصة منشورة',
  );

  return result ?? false;
}

Future<bool> showLessonDeleteDialog(
  BuildContext context, {
  required String lessonTitle,
}) async {
  final bool? result = await CustomDialog.showDelete(
    context,
    title: 'حذف الحصة وملفاتها؟',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          lessonTitle,
          textAlign: TextAlign.center,
          style: AppTextStyle.font18TextLightBoldTajawal(),
        ),
        verticalSpace(10),
        const AppInfoCard(
          title: 'حذف نهائي للحصة',
          text: 'يشمل حذف المذكرة وتدريب الحصة وأسئلته. بقية حصص الكورس والتفعيلات تظل محفوظة.',
          color: ColorPalette.panelGlass,
        ),
      ],
    ),
    primaryText: 'تأكيد حذف الحصة وملحقاتها',
    secondaryText: 'رجوع بدون حذف',
  );

  return result ?? false;
}

Future<void> showLessonValidationDialog(BuildContext context) {
  return _showNotice(
    context,
    title: 'أكمل البيانات المطلوبة',
    infoTitle: 'أكمل بيانات الحصة',
    infoText: 'اسم الحصة مطلوب. أضف اسم الحصة ورابط فيديو صالحًا قبل النشر.',
    buttonText: 'العودة لإكمال الحصة',
  );
}

Future<void> showLessonYouTubeInvalidDialog(BuildContext context) {
  return _showNotice(
    context,
    title: 'رابط الفيديو غير صحيح',
    infoTitle: 'راجع رابط YouTube',
    infoText: 'استخدم رابط مشاهدة أو مشاركة صالحًا، وتأكد أن الفيديو غير محدود أو خاص ولا يمكن تضمينه.',
    buttonText: 'تعديل رابط الفيديو',
  );
}

Future<void> showLessonSaveErrorDialog(
  BuildContext context, {
  String? message,
}) {
  return _showNotice(
    context,
    title: 'تعذّر حفظ البيانات',
    infoTitle: 'تعذّر حفظ الحصة',
    infoText:
        message ??
        'بقيت بيانات الحصة في النموذج. تحقق من الاتصال ثم حاول مرة أخرى.',
    buttonText: 'إعادة المحاولة',
  );
}

Future<void> showLessonExamValidationDialog(BuildContext context) {
  return _showNotice(
    context,
    title: 'أكمل بيانات الامتحان',
    infoTitle: 'راجع بيانات التدريب',
    infoText: 'أضف اسم التدريب وسؤالًا واحدًا على الأقل. كل سؤال يحتاج أربعة اختيارات وإجابة صحيحة.',
    buttonText: 'العودة لإعدادات التدريب',
  );
}

Future<bool> showLessonExamRemoveDialog(BuildContext context) async {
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

Future<bool> showLessonQuestionDeleteDialog(BuildContext context) async {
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

Future<bool> showLessonQuestionImageRemoveDialog(BuildContext context) async {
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

Future<void> showLessonQuestionImageErrorDialog(BuildContext context) {
  return _showNotice(
    context,
    title: 'تعذّر رفع صورة السؤال',
    infoTitle: 'تعذّر رفع صورة السؤال',
    infoText: 'احتفظنا بالنص والاختيارات. تحقق من الصورة ثم حاول مرة أخرى.',
    buttonText: 'إعادة المحاولة',
  );
}

Future<LessonAttachment?> showLessonImagePicker(
  BuildContext context, {
  required LessonImageTarget target,
}) async {
  XFile? pickedFile;

  try {
    pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1920,
      maxHeight: 1920,
    );
  } catch (_) {
    if (context.mounted) await _showImageUploadError(context, target);
    return null;
  }

  if (pickedFile == null || !context.mounted) return null;

  if (!isSupportedImageFile(pickedFile.name)) {
    await _showInvalidFile(context, isMemo: false);
    return null;
  }

  final int sizeBytes;

  try {
    sizeBytes = await File(pickedFile.path).length();
  } catch (_) {
    if (context.mounted) await _showImageUploadError(context, target);
    return null;
  }

  if (!context.mounted) return null;

  if (sizeBytes > _maxAttachmentBytes) {
    await _showInvalidFile(context, isMemo: false);
    return null;
  }

  final bool? confirmed = await CustomDialog.showConfirm(
    context,
    title: target == LessonImageTarget.lessonCover
        ? 'رفع صورة الحصة'
        : 'رفع صورة السؤال',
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
          '${fileExtensionOf(pickedFile.name).toUpperCase()} · '
          '${formatFileSize(sizeBytes)}',
          textAlign: TextAlign.center,
          style: AppTextStyle.font13TextMutedRegularTajawal(),
        ),
      ],
    ),
    primaryText: 'اختيار الصورة',
    secondaryText: 'إلغاء',
  );

  if (confirmed != true) return null;

  return LessonAttachment(
    path: pickedFile.path,
    name: pickedFile.name,
    sizeBytes: sizeBytes,
  );
}

Future<LessonMemoAction?> showLessonMemoOptionsDialog(
  BuildContext context, {
  required String memoName,
}) {
  return showDialog<LessonMemoAction>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (BuildContext dialogContext) => CustomDialog(
      title: 'مذكرة الحصة',
      subtitle: 'راجع البيانات قبل المتابعة',
      body: _MemoFileRow(name: memoName),
      primaryButtonText: 'استبدال المذكرة',
      secondaryButtonText: 'إلغاء',
      tertiaryButtonText: 'حذف المذكرة',
      onPrimaryPressed: () =>
          Navigator.of(dialogContext).pop(LessonMemoAction.replace),
      onTertiaryPressed: () =>
          Navigator.of(dialogContext).pop(LessonMemoAction.remove),
    ),
  );
}

Future<bool> showLessonMemoRemoveConfirmDialog(BuildContext context) async {
  final bool? result = await CustomDialog.showConfirm(
    context,
    title: 'حذف المذكرة؟',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: const AppInfoCard(
      title: 'حذف المرفق',
      text: 'لن يتم حذف بيانات الحصة أو الفيديو أو التدريب.',
      color: ColorPalette.panelGlass,
    ),
    primaryText: 'تأكيد إزالة المذكرة',
    secondaryText: 'إلغاء',
  );

  return result ?? false;
}

Future<LessonUnsavedAction?> showLessonUnsavedChangesDialog(
  BuildContext context,
) {
  return showDialog<LessonUnsavedAction>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (BuildContext dialogContext) => CustomDialog(
      title: 'تغييرات غير محفوظة',
      subtitle: 'راجع البيانات قبل المتابعة',
      body: const AppInfoCard(
        title: 'احفظ التغييرات أولًا',
        text: 'إذا غادرت الآن، ستُفقد التغييرات التي لم تحفظها في الحصة.',
        color: ColorPalette.panelGlass,
      ),
      primaryButtonText: 'حفظ التغييرات',
      secondaryButtonText: 'تجاهل التغييرات',
      tertiaryButtonText: 'متابعة التحرير',
      onPrimaryPressed: () =>
          Navigator.of(dialogContext).pop(LessonUnsavedAction.save),
      onSecondaryPressed: () =>
          Navigator.of(dialogContext).pop(LessonUnsavedAction.discard),
      onTertiaryPressed: () =>
          Navigator.of(dialogContext).pop(LessonUnsavedAction.resume),
    ),
  );
}

Future<LessonExamUnsavedAction?> showLessonExamUnsavedChangesDialog(
  BuildContext context,
) {
  return showDialog<LessonExamUnsavedAction>(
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
          Navigator.of(dialogContext).pop(LessonExamUnsavedAction.save),
      onSecondaryPressed: () =>
          Navigator.of(dialogContext).pop(LessonExamUnsavedAction.discard),
      onTertiaryPressed: () =>
          Navigator.of(dialogContext).pop(LessonExamUnsavedAction.resume),
    ),
  );
}

Future<LessonAttachment?> showLessonMemoPicker(BuildContext context) async {
  PlatformFile? file;

  try {
    file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const <String>['pdf'],
    );
  } catch (_) {
    if (context.mounted) await _showMemoUploadError(context);
    return null;
  }

  if (file == null || !context.mounted) return null;

  final String path = file.path ?? '';
  final int sizeBytes = file.lengthSync() ?? await file.length() ?? 0;

  if (!context.mounted) return null;

  if (path.trim().isEmpty ||
      fileExtensionOf(file.name) != 'pdf' ||
      sizeBytes > _maxAttachmentBytes) {
    await _showInvalidFile(context, isMemo: true);
    return null;
  }

  final bool? confirmed = await CustomDialog.showConfirm(
    context,
    title: 'إرفاق مذكرة الحصة',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppInfoCard(
          title: 'اختر ملف المذكرة',
          text: 'ستُرفق المذكرة بهذه الحصة ويمكن للطالب عرضها بعد النشر.',
          color: ColorPalette.panelGlass,
        ),
        verticalSpace(12),
        Row(
          children: [
            Icon(
              Icons.description_outlined,
              size: 24.r,
              color: ColorPalette.teal200,
            ),
            horizontalSpace(10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    file.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.font14TextLightBoldTajawal(),
                  ),
                  verticalSpace(2),
                  Text(
                    'PDF · ${formatFileSize(sizeBytes)}',
                    style: AppTextStyle.font12TextMutedRegularTajawal(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
    primaryText: 'اختيار المذكرة',
    secondaryText: 'إلغاء',
  );

  if (confirmed != true) return null;

  return LessonAttachment(path: path, name: file.name, sizeBytes: sizeBytes);
}

Future<void> _showImageUploadError(
  BuildContext context,
  LessonImageTarget target,
) {
  final bool isCover = target == LessonImageTarget.lessonCover;

  return _showNotice(
    context,
    title: isCover ? 'تعذّر رفع صورة الحصة' : 'تعذّر رفع صورة السؤال',
    infoTitle: 'لم يكتمل الرفع',
    infoText: 'احتفظنا ببيانات الحصة. تحقق من الاتصال ثم حاول مرة أخرى.',
    buttonText: 'إعادة المحاولة',
  );
}

Future<void> _showMemoUploadError(BuildContext context) {
  return _showNotice(
    context,
    title: 'تعذّر رفع المذكرة',
    infoTitle: 'لم يكتمل الرفع',
    infoText: 'بقيت بيانات الحصة محفوظة في النموذج. تحقق من الاتصال ثم حاول مرة أخرى.',
    buttonText: 'إعادة المحاولة',
  );
}

Future<void> _showInvalidFile(BuildContext context, {required bool isMemo}) {
  return _showNotice(
    context,
    title: 'الملف غير مدعوم',
    infoTitle: 'تعذّر استخدام هذا الملف',
    infoText: isMemo
        ? 'المذكرة يجب أن تكون ملف PDF بحجم لا يزيد عن ٢٤ ميجابايت.'
        : 'استخدم صورة JPG أو PNG بحجم لا يزيد عن ٢٤ ميجابايت.',
    buttonText: isMemo ? 'اختيار ملف PDF آخر' : 'اختيار صورة أخرى',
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

class _MemoFileRow extends StatelessWidget {
  const _MemoFileRow({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.description_outlined,
          size: 24.r,
          color: ColorPalette.teal200,
        ),
        horizontalSpace(10),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyle.font14TextLightBoldTajawal(),
          ),
        ),
      ],
    );
  }
}
