import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/features/exams/presentation/args/exam_args.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/edit_exam_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/edit_exam_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_create_screen_content_widget/exam_create_form.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_create_screen_content_widget/exam_create_state/exams_create_failure_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_create_screen_content_widget/exam_create_state/exams_create_loading_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_dialogs/exam_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExamEditScreenContent extends StatelessWidget {
  const ExamEditScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EditExamCubit, EditExamState>(
      builder: (BuildContext context, EditExamState state) {
        final EditExamCubit cubit = context.read<EditExamCubit>();

        return switch (state) {
          EditExamLoading() => const ExamsCreateLoadingState(
            title: 'تعديل الامتحان',
          ),
          EditExamError(:final error) => ExamsCreateFailureState(
            title: 'تعديل الامتحان',
            noticeTitle: 'تعذّر تحميل الامتحان',
            message: error.message,
            onRetry: cubit.retry,
          ),
          EditExamReady() => ExamCreateForm(
            key: ValueKey<String>(
              '${state.exam.examId}_${state.exam.updatedAt}',
            ),
            grades: state.grades,
            isEditing: true,
            initialExamName: state.exam.examName,
            initialGradeId: state.exam.gradeId,
            initialDurationMinutes: state.exam.durationMinutes,
            initialIsPublished: state.exam.isPublished,
            isBusy: state.isOperating,
            onSave:
                (
                  String examName,
                  String gradeId,
                  int durationMinutes,
                  bool isPublished,
                  bool goToQuestions,
                ) async {
                  if (goToQuestions) {
                    final EditExamState currentState = cubit.state;

                    if (currentState is EditExamReady &&
                        currentState.operationSucceeded) {
                      cubit.clearOperationResult();

                      await Navigator.of(context).pushNamed(
                        RouteNames.examQuestionsScreen,
                        arguments: ExamQuestionsArgs(examId: state.exam.examId),
                      );
                      return;
                    }

                    await cubit.saveChanges(
                      examName: examName,
                      gradeId: gradeId,
                      durationMinutes: durationMinutes,
                      isPublished: isPublished,
                    );
                    if (!context.mounted) return;
                    _handleShowAppToast(
                      context,
                      cubit,
                      goToQuestions: goToQuestions,
                      isPublished: isPublished,
                    );
                    return;
                  }

                  await cubit.saveChanges(
                    examName: examName,
                    gradeId: gradeId,
                    durationMinutes: durationMinutes,
                    isPublished: isPublished,
                  );

                  if (context.mounted) {
                    _handleShowAppToast(
                      context,
                      cubit,
                      goToQuestions: goToQuestions,
                      isPublished: isPublished,
                    );
                  }
                },
          ),
        };
      },
    );
  }

  void _handleShowAppToast(
    BuildContext context,
    EditExamCubit cubit, {
    required bool goToQuestions,
    required bool isPublished,
  }) {
    if (!context.mounted) return;

    final EditExamState current = cubit.state;

    if (current is! EditExamReady) return;

    if (current.operationSucceeded) {
      if (goToQuestions) {
        cubit.clearOperationResult();

        Navigator.of(context).pushNamed(
          RouteNames.examQuestionsScreen,
          arguments: ExamQuestionsArgs(examId: current.exam.examId),
        );
        return;
      }
      final bool? publishChange = isPublished == current.exam.isPublished
          ? null
          : isPublished;
      final message = publishChange == null
          ? 'تم حفظ التغييرات'
          : publishChange
          ? 'تم نشر الامتحان'
          : 'تم إلغاء نشر الامتحان';
      showAppToast(context, message: message);
      Navigator.of(context).pop(true);
    }

    final error = current.operationError;

    if (error != null) {
      showExamSaveErrorDialog(context, message: error.message);
    }
  }
}
