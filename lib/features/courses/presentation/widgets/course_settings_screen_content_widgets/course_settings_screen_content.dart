import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/edit_course_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/edit_course_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_dialogs/course_dialogs.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_settings_screen_content_widgets/course_settings_body.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseSettingsScreenContent extends StatelessWidget {
  const CourseSettingsScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EditCourseCubit, EditCourseState>(
      builder: (BuildContext context, EditCourseState state) {
        final EditCourseCubit cubit = context.read<EditCourseCubit>();
        Future<void> handleBack() => _handleBack(context, cubit, state);

        return PopScope(
          canPop: !state.hasChanges && !state.isActionInProgress,
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (didPop) return;

            handleBack();
          },
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                child: CustomScreenHeader(
                  title: 'إعدادات الكورس',
                  subtitle: 'إدارة المحتوى والبيانات',
                  onBack: handleBack,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  child: _buildBody(context, cubit, state),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    EditCourseCubit cubit,
    EditCourseState state,
  ) {
    if (state.hasPageFailure) {
      return AppNoticeCard(
        title: 'تعذّر تحميل بيانات الكورس',
        message: state.pageError?.message ?? 'يمكنك إعادة المحاولة.',
        footer: CustomButton(
          text: 'إعادة المحاولة',
          onPressed: cubit.retry,
          height: 48.h,
          background: ColorPalette.accent,
          foreground: ColorPalette.textPrimary,
          borderRadius: 24.r,
          textStyle: AppTextStyle.font14TextPrimaryBoldTajawal(),
        ),
      );
    }

    if (!state.isPageReady) {
      return AppLoadingIndicator(
        color: ColorPalette.teal200,
        size: 18,
        title: 'جارٍ تحميل بيانات الكورس',
      );
    }

    return CourseSettingsBody(
      displayName: state.name.trim().isEmpty ? 'كورس جديد' : state.name,
      gradeLabel: state.gradeLabel,
      accessLabel: state.isFree ? 'مجاني' : 'مدفوع',
      publishLabel: state.isPublished ? 'منشور' : 'غير منشور',
      isPublished: state.isPublished,
      hasChanges: state.hasChanges,
      isSaving: state.isSaving,
      onEditData: () => _openEditScreen(context, cubit),
      onPickGrade: () => _pickGrade(context, cubit, state),
      onPickAccess: () => _pickAccess(context, cubit, state),
      onTogglePublish: () => cubit.setPublished(!state.isPublished),
      onSave: () => _save(context, cubit, state),
      onNoChanges: () => _showNoChangesToast(context),
    );
  }

  void _openEditScreen(BuildContext context, EditCourseCubit cubit) {
    Navigator.of(context)
        .pushNamed(RouteNames.courseEditScreen, arguments: cubit);
  }

  Future<void> _pickGrade(
    BuildContext context,
    EditCourseCubit cubit,
    EditCourseState state,
  ) async {
    final GradeEntity? grade = await showCourseGradePicker(
      context,
      grades: state.grades,
      selectedGradeId: state.gradeId,
    );

    if (grade == null || !context.mounted || grade.gradeId == state.gradeId) {
      return;
    }

    if ((state.course?.subscriberCount ?? 0) > 0) {
      final bool confirmed = await showCourseTransferDialog(
        context,
        courseTitle: state.name,
        currentGradeLabel: state.gradeLabel,
        newGradeLabel: grade.name,
      );

      if (!confirmed || !context.mounted) return;
    }

    cubit.selectGrade(grade.gradeId);
  }

  Future<void> _pickAccess(
    BuildContext context,
    EditCourseCubit cubit,
    EditCourseState state,
  ) async {
    final bool? isFree = await showCourseAccessPicker(
      context,
      isFree: state.isFree,
    );

    if (isFree == null || !context.mounted || isFree == state.isFree) return;

    cubit.setFree(isFree);
  }

  Future<void> _handleBack(
    BuildContext context,
    EditCourseCubit cubit,
    EditCourseState state,
  ) async {
    if (state.isActionInProgress) return;

    if (!state.hasChanges) {
      Navigator.of(context).pop();
      return;
    }

    final CourseUnsavedAction? action = await showCourseUnsavedChangesDialog(
      context,
    );

    if (!context.mounted || action == null) return;

    switch (action) {
      case CourseUnsavedAction.save:
        await _save(context, cubit, state);
      case CourseUnsavedAction.discard:
        Navigator.of(context).pop();
      case CourseUnsavedAction.resume:
        break;
    }
  }

  Future<void> _save(
    BuildContext context,
    EditCourseCubit cubit,
    EditCourseState state,
  ) async {
    if (!state.isFormValid) {
      showAppToast(
        context,
        message: 'أكمل اسم الكورس ووصفه واختر الصف الدراسي أولاً',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    if (!state.hasChanges) {
      _showNoChangesToast(context);
      return;
    }

    final bool saved = await cubit.save();

    if (!context.mounted) return;

    if (saved) {
      showAppToast(context, message: 'تم حفظ التغييرات');
      Navigator.of(context).pop();
    } else {
      showAppToast(
        context,
        message: cubit.state.actionError?.message ?? 'تعذّر حفظ التغييرات',
        icon: Icons.error_outline_rounded,
      );
    }
  }

  void _showNoChangesToast(BuildContext context) {
    showAppToast(
      context,
      message: 'لا توجد تغييرات لحفظها',
      icon: Icons.info_outline_rounded,
    );
  }
}
