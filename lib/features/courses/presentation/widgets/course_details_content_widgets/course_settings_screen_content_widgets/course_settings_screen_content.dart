import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_draft.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_details_content_widgets/course_settings_screen_content_widgets/course_settings_body.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_dialogs/course_dialogs.dart';
import 'package:bta3_physia_admin/features/grades/data/models/grade_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseSettingsScreenContent extends StatelessWidget {
  const CourseSettingsScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseDetailsCubit, CourseDetailsState>(
      builder: (BuildContext context, CourseDetailsState state) {
        final CourseDetailsCubit cubit = context.read<CourseDetailsCubit>();
        final CourseModel? course = state.selectedCourse;

        final CourseDraft draft =
            state.draft ?? CourseDraft.fromCourse(course!);
        final bool hasChanges = draft.hasChangesFrom(course!);

        Future<void> handleBack() =>
            _handleBack(context, cubit, draft, course, hasChanges);

        return PopScope(
          canPop: !hasChanges,
          onPopInvokedWithResult: (bool didPop, Object? result) async {
            if (didPop) return;

            await handleBack();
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
                  child: CourseSettingsBody(
                    draft: draft,
                    hasChanges: hasChanges,
                    onEditData: () => _openDataScreen(context, cubit, draft),
                    onPickGrade: () =>
                        _pickGrade(context, cubit, draft, course),
                    onPickAccess: () => _pickAccess(context, cubit, draft),
                    onSave: () => _save(context, cubit, draft),
                    onNoChanges: () => _showNoChangesToast(context),
                    onDelete: () => _deleteCourse(context, cubit, course),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openDataScreen(
    BuildContext context,
    CourseDetailsCubit cubit,
    CourseDraft draft,
  ) {
    cubit.updateDraft(draft);
    Navigator.of(context)
        .pushNamed(RouteNames.courseDataScreen, arguments: cubit);
  }

  Future<void> _pickGrade(
    BuildContext context,
    CourseDetailsCubit cubit,
    CourseDraft draft,
    CourseModel course,
  ) async {
    final GradeModel? grade = await showCourseGradePicker(
      context,
      selectedGradeId: draft.gradeId,
    );

    if (grade == null || !context.mounted || grade.id == draft.gradeId) return;

    if (course.subscriberCount > 0) {
      final bool confirmed = await showCourseTransferDialog(
        context,
        courseTitle: draft.title,
        currentGradeLabel: draft.gradeLabel,
        newGradeLabel: grade.name,
      );

      if (!confirmed || !context.mounted) return;
    }

    cubit.updateDraft(draft.copyWith(gradeId: grade.id));
  }

  Future<void> _pickAccess(
    BuildContext context,
    CourseDetailsCubit cubit,
    CourseDraft draft,
  ) async {
    final CourseAccess? access = await showCourseAccessPicker(
      context,
      current: draft.access,
    );

    if (access == null || !context.mounted) return;

    cubit.updateDraft(draft.copyWith(access: access));
  }

  Future<void> _handleBack(
    BuildContext context,
    CourseDetailsCubit cubit,
    CourseDraft draft,
    CourseModel course,
    bool hasChanges,
  ) async {
    if (!hasChanges) {
      Navigator.of(context).pop();
      return;
    }

    final CourseUnsavedAction? action = await showCourseUnsavedChangesDialog(
      context,
    );

    if (!context.mounted || action == null) return;

    switch (action) {
      case CourseUnsavedAction.save:
        await _save(context, cubit, draft);
      case CourseUnsavedAction.discard:
        cubit.updateDraft(CourseDraft.fromCourse(course));
        if (context.mounted) Navigator.of(context).pop();
      case CourseUnsavedAction.resume:
        break;
    }
  }

  Future<void> _save(
    BuildContext context,
    CourseDetailsCubit cubit,
    CourseDraft draft,
  ) async {
    if (!draft.isValid) {
      showAppToast(
        context,
        message: 'أكمل اسم الكورس واختر الصف الدراسي أولاً',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    final bool saved = await cubit.saveDraft(draft);

    if (!context.mounted) return;

    if (saved) {
      showAppToast(context, message: 'تم حفظ التغييرات');
      Navigator.of(context).pop();
    } else {
      showAppToast(
        context,
        message: cubit.state.courseErrorMessage ?? 'تعذّر حفظ التغييرات',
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

  Future<void> _deleteCourse(
    BuildContext context,
    CourseDetailsCubit cubit,
    CourseModel course,
  ) async {
    final bool confirmed = await showCourseDeleteDialog(
      context,
      courseTitle: course.title,
    );

    if (!confirmed || !context.mounted) return;

    final bool deleted = await cubit.deleteSelectedCourse();

    if (!context.mounted) return;

    if (deleted) {
      showAppToast(context, message: 'تم حذف الكورس');
      Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
    } else {
      showAppToast(
        context,
        message: 'تعذّر حذف الكورس، حاول مرة أخرى',
        icon: Icons.error_outline_rounded,
      );
    }
  }
}
