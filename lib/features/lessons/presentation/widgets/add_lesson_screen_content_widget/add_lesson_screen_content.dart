import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/args/lesson_args.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/add_lesson_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/add_lesson_pdf_picker_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/add_lesson_pdf_picker_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/add_lesson_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/add_lesson_screen_content_widget/add_lesson_form.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lesson_dialogs/lesson_dialogs.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lessons_state/lessons_failure_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lessons_state/lessons_loading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddLessonScreenContent extends StatelessWidget {
  const AddLessonScreenContent({super.key, required this.args});

  final LessonDataScreenArgs args;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AddLessonCubit, AddLessonState>(
          listener: _onLessonListener,
        ),
        BlocListener<AddLessonPdfPickerCubit, AddLessonPdfPickerState>(
          listener: _onPdfPickerListener,
        ),
      ],
      child: BlocBuilder<AddLessonCubit, AddLessonState>(
        builder: (BuildContext context, AddLessonState state) {
          final AddLessonCubit cubit = context.read<AddLessonCubit>();

          return PopScope(
            canPop: !state.isSubmitting,
            child: AbsorbPointer(
              absorbing: state.isSubmitting,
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
                      onBack: () => Navigator.of(context).pop(),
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
    AddLessonCubit cubit,
    AddLessonState state,
  ) {
    if (state.hasPageFailure) {
      return LessonsFailureState(
        message: state.error?.message ?? 'تعذر تحميل بيانات الصفحة.',
        onRetry: cubit.load,
      );
    }
    if (!state.isPageReady) {
      return const LessonsLoadingState();
    }

    return AddLessonForm(
      courseTitle: args.courseTitle,
      courseId: args.courseId,
      isBusy: state.isSubmitting,
      isPublished: state.isPublished,
      onTitleChanged: cubit.changeTitle,
      onSubtitleChanged: cubit.changeSubtitle,
      onYoutubeChanged: cubit.changeYoutubeUrl,
      onTogglePublished: () {
        cubit.changePublicationStatus(!state.isPublished);
      },
      onSave: () => _submit(context, cubit, state),
      state: state,
    );
  }

  Future<void> _onLessonListener(
    BuildContext context,
    AddLessonState state,
  ) async {
    if (!context.mounted) {
      return;
    }

    final AddLessonCubit cubit = context.read<AddLessonCubit>();

    if (state.submissionSucceeded) {
      final bool published = state.isPublished;

      cubit.consumeSubmissionResult();

      showAppToast(
        context,
        message: published ? 'تم حفظ الحصة ونشرها' : 'تم حفظ الحصة',
      );

      Navigator.of(context).pop();

      return;
    }

    if (state.submissionFailed) {
      final String? message = state.error?.message;

      cubit.consumeSubmissionResult();

      await showLessonSaveErrorDialog(context, message: message);
    }
  }

  Future<void> _onPdfPickerListener(
    BuildContext context,
    AddLessonPdfPickerState pickerState,
  ) async {
    if (!context.mounted) {
      return;
    }

    final AddLessonCubit cubit = context.read<AddLessonCubit>();
    final file = pickerState.selectedFile;

    if (pickerState.isSelected && file != null) {
      final String path = file.path ?? '';
      final int sizeInBytes = await file.length() ?? 0;

      if (!context.mounted) {
        return;
      }

      if (path.trim().isNotEmpty && sizeInBytes > 0) {
        cubit.selectPdf(
          AddLessonPdfFile(
            name: file.name,
            path: path,
            sizeInBytes: sizeInBytes,
          ),
        );
      }
    } else if (pickerState.isInitial) {
      cubit.removePdf();
    }

    if (!context.mounted) {
      return;
    }

    if (pickerState.hasFailure) {
      showAppToast(
        context,
        message: pickerState.errorMessage!,
        icon: Icons.error_outline_rounded,
      );

      context.read<AddLessonPdfPickerCubit>().consumeFailure();
    }
  }

  void _submit(
    BuildContext context,
    AddLessonCubit cubit,
    AddLessonState state,
  ) {
    if (!state.hasValidTitle || !state.hasValidSubtitle) {
      showLessonValidationDialog(context);
      return;
    }

    if (!state.hasValidYoutubeUrl) {
      showLessonYouTubeInvalidDialog(context);
      return;
    }

    if (!state.hasValidPdf) {
      showAppToast(
        context,
        message: 'ملف PDF المحدد غير صالح',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    cubit.createLesson();
  }
}
