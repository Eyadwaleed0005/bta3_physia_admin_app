import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/args/lesson_args.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/edit_lesson_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/edit_lesson_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/edit_lesson_screen_content_widget/edit_lesson_form.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lesson_dialogs/lesson_dialogs.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lessons_state/lessons_failure_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lessons_state/lessons_loading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EditLessonScreenContent extends StatelessWidget {
  const EditLessonScreenContent({super.key, required this.args});

  final LessonDataScreenArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocListener<EditLessonCubit, EditLessonState>(
      listener: _onLessonStateChanged,
      child: BlocBuilder<EditLessonCubit, EditLessonState>(
        builder: (BuildContext context, EditLessonState state) {
          final EditLessonCubit cubit = context.read<EditLessonCubit>();

          return PopScope(
            canPop: !state.isActionInProgress,
            child: AbsorbPointer(
              absorbing: state.isActionInProgress,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 12.h,
                    ),
                    child: CustomScreenHeader(
                      title: 'بيانات الحصة',
                      subtitle: 'الحصة تابعة للكورس الحالي',
                      onBack: state.isActionInProgress
                          ? () {}
                          : () => Navigator.of(context).pop(),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 28.h),
                      child: _buildBody(context, cubit, state),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    EditLessonCubit cubit,
    EditLessonState state,
  ) {
    if (state.hasPageFailure) {
      return LessonsFailureState(
        message:
            state.pageError?.message ??
            'تعذّر تحميل بيانات الحصة. حاول مرة أخرى.',
        onRetry: cubit.retry,
      );
    }

    if (!state.isPageReady) {
      return const LessonsLoadingState();
    }

    return EditLessonForm(
      courseTitle: args.courseTitle,
      courseId: args.courseId,
      pdfFileName: state.displayedPdfFileName.trim(),
      lessonId: args.lessonId!,
      isBusy: state.isActionInProgress,
      isPublished: state.isPublished,
      onTitleChanged: cubit.changeTitle,
      onSubtitleChanged: cubit.changeSubtitle,
      onYoutubeChanged: cubit.changeYoutubeUrl,
      onTogglePublished: () {
        cubit.changePublicationStatus(!state.isPublished);
      },
      state: state,
      onSave: () => _submit(context, cubit, state),
      onDelete: () => _confirmDelete(context, cubit, state),
    );
  }

  Future<void> _onLessonStateChanged(
    BuildContext context,
    EditLessonState state,
  ) async {
    if (!context.mounted) {
      return;
    }

    final EditLessonCubit cubit = context.read<EditLessonCubit>();

    if (state.updateSucceeded) {
      cubit.consumeActionResult();

      showAppToast(context, message: 'تم حفظ التغييرات');
      Navigator.of(context).pop();

      return;
    }

    if (state.deleteSucceeded) {
      cubit.consumeActionResult();

      showAppToast(context, message: 'تم حذف الحصة');
      Navigator.of(context).pop();

      return;
    }

    if (state.updateFailed) {
      final String? message = state.actionError?.message;

      cubit.consumeActionResult();

      await showLessonSaveErrorDialog(context, message: message);

      return;
    }

    if (state.deleteFailed) {
      final String? message = state.actionError?.message;

      cubit.consumeActionResult();

      showAppToast(
        context,
        message: message ?? 'تعذّر حذف الحصة، حاول مرة أخرى',
        icon: Icons.error_outline_rounded,
      );
    }
  }

  void _submit(
    BuildContext context,
    EditLessonCubit cubit,
    EditLessonState state,
  ) {
    if (!state.hasValidTitle || !state.hasValidSubtitle) {
      showLessonValidationDialog(context);
      return;
    }

    if (!state.hasValidYoutubeUrl) {
      showLessonYouTubeInvalidDialog(context);
      return;
    }

    if (!state.hasValidReplacementPdf) {
      showAppToast(
        context,
        message: 'ملف PDF المحدد غير صالح',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    if (!state.hasChanges) {
      showAppToast(context, message: 'لا توجد تغييرات للحفظ');
      return;
    }

    cubit.updateLesson();
  }

  Future<void> _confirmDelete(
    BuildContext context,
    EditLessonCubit cubit,
    EditLessonState state,
  ) async {
    if (state.isActionInProgress) return;
    final bool confirmed = await showLessonDeleteDialog(
      context,
      lessonTitle: state.lesson?.title ?? '',
    );

    if (!confirmed || !context.mounted) {
      return;
    }

    cubit.deleteLesson();
  }
}
