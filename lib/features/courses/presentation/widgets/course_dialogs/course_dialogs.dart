import 'dart:async';
import 'dart:io';

import 'package:bta3_physia_admin/core/helper/app_validator.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_dialog.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_image_file.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_subscription_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_subscribers_screen_content_widgets/course_subscriber_search_dialog.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/courses_screen_content_widgets/course_cover.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

enum CourseUnsavedAction { save, discard, resume }

const int _maximumCourseImageSizeInBytes = 5 * 1024 * 1024;

Future<StudentModel?> showCourseSubscriberSearchDialog(
  BuildContext context,
) async {
  final CourseSubscriptionCubit cubit = context.read<CourseSubscriptionCubit>();

  cubit.clearSearch();
  unawaited(cubit.loadStudentsForSearch());

  final StudentModel? selectedStudent = await showDialog<StudentModel>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => BlocProvider<CourseSubscriptionCubit>.value(
      value: cubit,
      child: const CustomDialog(
        title: 'أدخل بريد الطالب',
        subtitle: 'راجع البيانات قبل المتابعة',
        type: CustomDialogType.notice,
        showPrimaryButton: false,
        body: CourseSubscriberSearchBody(),
      ),
    ),
  );

  cubit.clearSearch();

  return selectedStudent;
}

Future<GradeEntity?> showCourseGradePicker(
  BuildContext context, {
  required List<GradeEntity> grades,
  required String selectedGradeId,
}) {
  return showDialog<GradeEntity>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (BuildContext dialogContext) => CustomDialog(
      title: 'الصف الدراسي',
      subtitle: 'حدد الطلاب المتاح ليهم الكورس',
      showPrimaryButton: false,
      showSecondaryButton: false,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'اختر صفاً واحداً',
            style: AppTextStyle.font16TextLightBoldTajawal(),
          ),
          verticalSpace(8),
          if (grades.isEmpty)
            const AppInfoCard(
              text: 'لا توجد صفوف دراسية متاحة حاليًا.',
              color: ColorPalette.panelGlass,
            )
          else
            for (final GradeEntity grade in grades)
              Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: AppActionTile(
                  title: grade.name,
                  subtitle: 'تطبيق الصف والعودة للكورس',
                  icon: Icons.school_outlined,
                  isSelected: grade.gradeId == selectedGradeId,
                  onTap: () => Navigator.of(dialogContext).pop(grade),
                ),
              ),
        ],
      ),
    ),
  );
}

Future<bool?> showCourseAccessPicker(
  BuildContext context, {
  required bool isFree,
}) async {
  final bool? choice = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (BuildContext dialogContext) => CustomDialog(
      title: 'نوع الكورس والتفعيل',
      subtitle: 'راجع البيانات قبل المتابعة',
      showPrimaryButton: false,
      showSecondaryButton: false,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'إعدادات الوصول',
            style: AppTextStyle.font16TextLightBoldTajawal(),
          ),
          verticalSpace(8),
          AppActionTile(
            title: 'كورس مجاني',
            subtitle: 'متاح لجميع طلاب الصف المحدد',
            icon: Icons.lock_open_outlined,
            isSelected: isFree,
            onTap: () => Navigator.of(dialogContext).pop(true),
          ),
          verticalSpace(10),
          AppActionTile(
            title: 'كورس مدفوع',
            subtitle: 'يحتاج تفعيلاً لكل طالب',
            icon: Icons.lock_outline_rounded,
            isSelected: !isFree,
            onTap: () => Navigator.of(dialogContext).pop(false),
          ),
          verticalSpace(12),
          const AppInfoCard(
            title: 'الاشتراك مرتبط بالطلاب',
            text: 'عدد المشتركين المدفوعين يعتمد على التفعيلات الحالية فقط.',
            color: ColorPalette.panelGlass,
          ),
        ],
      ),
    ),
  );

  if (choice == null || !context.mounted) return null;

  final bool explained = choice
      ? await showCourseFreeAccessExplanation(context)
      : await showCoursePaidAccessExplanation(context);

  if (!explained || !context.mounted) return null;

  return choice;
}

Future<bool> showCourseFreeAccessExplanation(BuildContext context) async {
  final bool? result = await CustomDialog.showConfirm(
    context,
    title: 'كورس متاح مجانًا',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: const AppInfoCard(
      title: 'متاح مجانًا',
      text: 'لا يحتاج تفعيل اشتراك. تظهر الإتاحة المجانية لكل طلاب الصف بدون حساب مشتركين.',
      color: ColorPalette.panelGlass,
    ),
    primaryText: 'تطبيق المجانية',
    secondaryText: 'رجوع بدون تغيير',
  );

  return result ?? false;
}

Future<bool> showCoursePaidAccessExplanation(BuildContext context) async {
  final bool? result = await CustomDialog.showConfirm(
    context,
    title: 'كورس يتطلب التفعيل',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: const AppInfoCard(
      title: 'تفعيل يدوي',
      text: 'الوصول يبدأ بعد تفعيل الطالب من صفحة المشتركين.',
      color: ColorPalette.panelGlass,
    ),
    primaryText: 'تطبيق الإعدادات',
    secondaryText: 'رجوع بدون تغيير',
  );

  return result ?? false;
}

Future<bool> showCourseDeleteDialog(
  BuildContext context, {
  required String courseTitle,
}) async {
  final bool? result = await CustomDialog.showDelete(
    context,
    title: 'حذف الكورس بالكامل؟',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          courseTitle,
          textAlign: TextAlign.center,
          style: AppTextStyle.font18TextLightBoldTajawal(),
        ),
        verticalSpace(10),
        const AppInfoCard(
          title: 'سيُحذف كل ما يتبع الكورس',
          text: 'ستُحذف كل الحصص وملفات PDF وصور الحصص واسئلة تدريبات الحصص نهائيًا، ولن يمكن استعادتها.',
          color: ColorPalette.panelGlass,
        ),
      ],
    ),
    primaryText: 'تأكيد حذف الكورس',
    secondaryText: 'رجوع بدون حذف',
  );

  return result ?? false;
}

Future<CourseUnsavedAction?> showCourseUnsavedChangesDialog(
  BuildContext context,
) {
  return showDialog<CourseUnsavedAction>(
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
          Navigator.of(dialogContext).pop(CourseUnsavedAction.save),
      onSecondaryPressed: () =>
          Navigator.of(dialogContext).pop(CourseUnsavedAction.discard),
      onTertiaryPressed: () =>
          Navigator.of(dialogContext).pop(CourseUnsavedAction.resume),
    ),
  );
}

Future<bool> showCourseTransferDialog(
  BuildContext context, {
  required String courseTitle,
  required String currentGradeLabel,
  required String newGradeLabel,
}) async {
  final bool? result = await CustomDialog.showConfirm(
    context,
    title: 'تأكيد نقل الكورس',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          courseTitle,
          textAlign: TextAlign.center,
          style: AppTextStyle.font18TextLightBoldTajawal(),
        ),
        verticalSpace(10),
        _GradeTransferRow(label: 'الصف الحالي', value: currentGradeLabel),
        verticalSpace(6),
        _GradeTransferRow(label: 'الصف الجديد', value: newGradeLabel),
        verticalSpace(12),
        const AppInfoCard(
          title: 'التفعيلات تظل محفوظة',
          text: 'طلاب الصف القديم لن يستطيعوا الوصول من الصف القديم، والوصول يطلب الصف الجديد مع تفعيل الكورس المدفوع.',
          color: ColorPalette.panelGlass,
        ),
      ],
    ),
    primaryText: 'تأكيد الصف الجديد',
    secondaryText: 'الاحتفاظ بالصف الحالي',
  );

  return result ?? false;
}

Future<CourseImageFile?> showCourseCoverPickerDialog(
  BuildContext context,
) async {
  XFile? pickedFile;

  try {
    pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1920,
      maxHeight: 1920,
    );
  } catch (_) {
    if (context.mounted) await showCourseUploadErrorDialog(context);
    return null;
  }

  if (pickedFile == null || !context.mounted) return null;

  final XFile file = pickedFile;
  final String extension = AppValidator.fileExtensionOf(file.name);
  const Set<String> supportedExtensions = <String>{
    'jpg',
    'jpeg',
    'png',
    'webp',
  };

  if (!supportedExtensions.contains(extension)) {
    await showCourseInvalidImageDialog(context);
    return null;
  }

  final int sizeBytes;

  try {
    sizeBytes = await File(file.path).length();
  } catch (_) {
    if (context.mounted) await showCourseUploadErrorDialog(context);
    return null;
  }

  if (sizeBytes > _maximumCourseImageSizeInBytes) {
    if (context.mounted) await showCourseInvalidImageDialog(context);
    return null;
  }

  if (!context.mounted) return null;

  final bool? picked = await CustomDialog.showConfirm(
    context,
    title: 'رفع غلاف الكورس',
    subtitle: 'راجع البيانات قبل المتابعة',
    message: 'صور الجهاز',
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CourseCover(coverSource: file.path),
        verticalSpace(10),
        Text(
          file.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppTextStyle.font14TextLightBoldTajawal(),
        ),
        verticalSpace(2),
        Text(
          '${extension.toUpperCase()} · ${AppValidator.formatFileSize(sizeBytes)}',
          textAlign: TextAlign.center,
          style: AppTextStyle.font13TextMutedRegularTajawal(),
        ),
      ],
    ),
    primaryText: 'اختيار الصورة',
    secondaryText: 'إلغاء',
  );

  if (picked != true || !context.mounted) return null;

  try {
    final bytes = await File(file.path).readAsBytes();

    return CourseImageFile(
      name: file.name,
      sizeInBytes: sizeBytes,
      bytes: bytes,
      path: file.path,
    );
  } catch (_) {
    if (context.mounted) await showCourseUploadErrorDialog(context);
    return null;
  }
}

Future<void> showCourseInvalidImageDialog(BuildContext context) {
  return CustomDialog.showNotice(
    context,
    title: 'صيغة الصورة غير مدعومة',
    subtitle: 'يمكنك إعادة المحاولة',
    body: const AppInfoCard(
      title: 'تعذّر استخدام هذا الملف',
      text: 'ارفع JPG أو PNG أو WEBP بحجم لا يزيد عن 5 ميجابايت. يفضل 360 × 200 بكسل.',
      color: ColorPalette.panelGlass,
    ),
    buttonText: 'اختيار صورة أخرى',
  );
}

Future<void> showCourseUploadErrorDialog(BuildContext context) {
  return CustomDialog.showNotice(
    context,
    title: 'تعذّر رفع الصورة',
    subtitle: 'يمكنك إعادة المحاولة',
    body: const AppInfoCard(
      title: 'انقطع الاتصال',
      text: 'حاول مرة أخرى. اسم الكورس وباقي البيانات محفوظة في النموذج.',
      color: ColorPalette.panelGlass,
    ),
    buttonText: 'إعادة المحاولة',
  );
}

Future<bool> showCourseEnrollmentConfirmDialog(
  BuildContext context, {
  required String studentName,
  required String studentEmail,
  required String courseTitle,
  required String gradeLabel,
}) async {
  final bool? result = await CustomDialog.showConfirm(
    context,
    title: 'تأكيد منح الوصول',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(studentName, style: AppTextStyle.font18TextLightBoldTajawal()),
        verticalSpace(4),
        Text(studentEmail, style: AppTextStyle.font12TextMutedRegularTajawal()),
        verticalSpace(12),
        const AppInfoCard(
          title: 'تفعيل اشتراك الطالب',
          text: 'سيتمكن الطالب من الوصول إلى محتوى الكورس. يمكنك إلغاء الاشتراك في أي وقت من قائمة المشتركين.',
          color: ColorPalette.panelGlass,
        ),
        verticalSpace(10),
        _GradeTransferRow(label: 'الكورس', value: courseTitle),
        verticalSpace(6),
        _GradeTransferRow(label: 'الصف', value: gradeLabel),
      ],
    ),
    primaryText: 'تأكيد التفعيل',
    secondaryText: 'رجوع بدون تغيير',
  );

  return result ?? false;
}

Future<bool> showCourseUnenrollDialog(
  BuildContext context, {
  required String studentName,
}) async {
  final bool? result = await CustomDialog.showConfirm(
    context,
    title: 'إلغاء اشتراك الطالب',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          studentName,
          textAlign: TextAlign.center,
          style: AppTextStyle.font18TextLightBoldTajawal(),
        ),
        verticalSpace(12),
        const AppInfoCard(
          title: 'إلغاء تفعيل الكورس',
          text: 'لن يتمكن الطالب من الوصول إلى محتوى الكورس حتى تعيد تفعيله.',
          color: ColorPalette.panelGlass,
        ),
      ],
    ),
    primaryText: 'إلغاء الاشتراك',
    secondaryText: 'رجوع بدون تغيير',
  );

  return result ?? false;
}

Future<void> showCourseEnrollmentMismatchDialog(
  BuildContext context, {
  required String courseGradeLabel,
  required String studentGradeLabel,
}) {
  return CustomDialog.showNotice(
    context,
    title: 'صف الطالب لا يطابق الكورس',
    subtitle: 'يمكنك إعادة المحاولة',
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppInfoCard(
          title: 'الصف خارج صلاحية الوصول',
          text: 'انتقل الطالب أو راجع صف الكورس قبل إعادة المحاولة. لن يتغير عدد المشتركين عند رفض التفعيل.',
          color: ColorPalette.panelGlass,
        ),
        verticalSpace(10),
        _GradeTransferRow(label: 'صف الكورس', value: courseGradeLabel),
        verticalSpace(6),
        _GradeTransferRow(label: 'صف الطالب', value: studentGradeLabel),
      ],
    ),
    buttonText: 'العودة للمشتركين',
  );
}

class _GradeTransferRow extends StatelessWidget {
  const _GradeTransferRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: AppTextStyle.font12TextMutedRegularTajawal()),
        const Spacer(),
        Text(
          value,
          style: AppTextStyle.font15TextSecondaryRegularTajawal().copyWith(
            color: ColorPalette.textLight,
          ),
        ),
      ],
    );
  }
}
