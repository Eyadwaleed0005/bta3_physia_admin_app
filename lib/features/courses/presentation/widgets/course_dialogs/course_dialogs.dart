import 'dart:async';
import 'dart:io';

import 'package:bta3_physia_admin/core/helper/app_validator.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_dialog.dart';
import 'package:bta3_physia_admin/core/widgets/custom_text_form_field.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_details_content_widgets/course_subscribers_screen_content_widgets/course_subscriber_search_dialog.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/courses_screen_content_widgets/course_cover.dart';
import 'package:bta3_physia_admin/features/grades/data/models/dummy_grades_data.dart';
import 'package:bta3_physia_admin/features/grades/data/models/grade_model.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

enum CourseUnsavedAction { save, discard, resume }

Future<StudentModel?> showCourseSubscriberSearchDialog(
  BuildContext context,
) async {
  final CourseDetailsCubit cubit = context.read<CourseDetailsCubit>();

  cubit.clearSearch();
  unawaited(cubit.loadStudentsForSearch());

  final StudentModel? selectedStudent = await showDialog<StudentModel>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => BlocProvider<CourseDetailsCubit>.value(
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

Future<GradeModel?> showCourseGradePicker(
  BuildContext context, {
  required String selectedGradeId,
}) {
  return showDialog<GradeModel>(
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
          for (final GradeModel grade in DummyGradesData.activeGrades)
            Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: AppActionTile(
                title: grade.name,
                subtitle: 'تطبيق الصف والعودة للكورس',
                icon: Icons.school_outlined,
                isSelected: grade.id == selectedGradeId,
                onTap: () => Navigator.of(dialogContext).pop(grade),
              ),
            ),
        ],
      ),
    ),
  );
}

Future<CourseAccess?> showCourseAccessPicker(
  BuildContext context, {
  required CourseAccess current,
  bool confirmSwitch = true,
}) async {
  final CourseAccess? choice = await showDialog<CourseAccess>(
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
            isSelected: current == CourseAccess.free,
            onTap: () => Navigator.of(dialogContext).pop(CourseAccess.free),
          ),
          verticalSpace(10),
          AppActionTile(
            title: 'كورس مدفوع',
            subtitle: 'يحتاج تفعيلاً لكل طالب',
            icon: Icons.lock_outline_rounded,
            isSelected: current == CourseAccess.paid,
            onTap: () => Navigator.of(dialogContext).pop(CourseAccess.paid),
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

  final bool explained = choice == CourseAccess.free
      ? await showCourseFreeAccessExplanation(context)
      : await showCoursePaidAccessExplanation(context);

  if (!explained || !context.mounted) return null;
  if (choice == current) return choice;
  if (!confirmSwitch) return choice;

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
          text: 'الحصص والتدريبات وملفات PDF وتسجيلات الحضور وتفعيلات الطلاب لن يمكن استعادتها.',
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

Future<String?> showCourseNameEditDialog(
  BuildContext context, {
  required String initialName,
}) {
  return showDialog<String>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => _CourseNameEditDialog(initialName: initialName),
  );
}

Future<String?> showCourseCoverPickerDialog(BuildContext context) async {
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

  if (!AppValidator.isSupportedImageFile(file.name)) {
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
        CourseCover(coverAsset: file.path, borderRadius: 18),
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

  return picked == true ? file.path : null;
}

Future<void> showCourseInvalidImageDialog(BuildContext context) {
  return CustomDialog.showNotice(
    context,
    title: 'صيغة الصورة غير مدعومة',
    subtitle: 'يمكنك إعادة المحاولة',
    body: const AppInfoCard(
      title: 'تعذّر استخدام هذا الملف',
      text: 'ارفع JPG أو PNG بحجم لا يزيد عن 5 ميجابايت. يفضل 360 × 200 بكسل.',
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
          text: 'سيتمكن الطالب من الوصول إلى محتوى الكورس. يمكنك منع الاشتراك في أي وقت من قائمة المشتركين.',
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

Future<bool> showCourseSubscriberStatusDialog(
  BuildContext context, {
  required CourseSubscriberModel subscriber,
}) async {
  final bool blocking = !subscriber.isBlocked;

  final bool? result = await CustomDialog.showConfirm(
    context,
    title: 'حالة اشتراك الطالب',
    subtitle: 'راجع البيانات قبل المتابعة',
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          subscriber.name,
          textAlign: TextAlign.center,
          style: AppTextStyle.font18TextLightBoldTajawal(),
        ),
        verticalSpace(4),
        Text(
          subscriber.email,
          textAlign: TextAlign.center,
          style: AppTextStyle.font12TextMutedRegularTajawal(),
        ),
        verticalSpace(12),
        AppInfoCard(
          title: blocking ? 'منع الاشتراك' : 'تفعيل الاشتراك',
          text: blocking
              ? 'لن يتمكن الطالب من الوصول إلى محتوى الكورس حتى تعيد تفعيله.'
              : 'سيتمكن الطالب من الوصول إلى محتوى الكورس مباشرة.',
          color: ColorPalette.panelGlass,
        ),
      ],
    ),
    primaryText: blocking ? 'منع الاشتراك' : 'تفعيل الاشتراك',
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

class _CourseNameEditDialog extends StatefulWidget {
  const _CourseNameEditDialog({required this.initialName});

  final String initialName;

  @override
  State<_CourseNameEditDialog> createState() => _CourseNameEditDialogState();
}

class _CourseNameEditDialogState extends State<_CourseNameEditDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomDialog(
      title: 'اسم الكورس',
      subtitle: 'راجع البيانات قبل المتابعة',
      body: CustomTextFormField(
        controller: _controller,
        hintText: 'اكتب اسم الكورس',
        labelText: 'اسم الكورس',
        textInputAction: TextInputAction.done,
        fillColor: ColorPalette.fieldFill,
        borderColor: ColorPalette.fieldBorder,
        focusedBorderColor: ColorPalette.teal200,
        textStyle: AppTextStyle.font14CreamRegularTajawal(),
        hintStyle: AppTextStyle.font13TextMutedRegularTajawal(),
        labelStyle: AppTextStyle.font13TextLightSemiBoldTajawal(),
        cursorColor: ColorPalette.accent,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        onSubmitted: (_) => _submit(),
      ),
      primaryButtonText: 'حفظ اسم الكورس',
      showSecondaryButton: false,
      onPrimaryPressed: _submit,
    );
  }

  void _submit() {
    final String name = _controller.text.trim();

    if (name.isEmpty) {
      showAppToast(
        context,
        message: 'أدخل اسم الكورس أولاً',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    Navigator.of(context).pop(name);
  }
}
