import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_dialogs/exam_dialogs.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_questions_screen_content_widget/exam_questions_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamQuestionsScreenContent extends StatelessWidget {
  const ExamQuestionsScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExamQuestionsCubit, ExamQuestionsState>(
      builder: (BuildContext context, ExamQuestionsState state) {
        final ExamQuestionsCubit cubit = context.read<ExamQuestionsCubit>();

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (didPop) return;

            _handleBack(context, cubit, state);
          },
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                child: CustomScreenHeader(
                  title: 'أسئلة الامتحان',
                  subtitle: 'الدرجة النهائية مجموع درجات الأسئلة',
                  onBack: () => _handleBack(context, cubit, state),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 28.h),
                  child: ExamQuestionsBody(cubit: cubit, state: state),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleBack(
    BuildContext context,
    ExamQuestionsCubit cubit,
    ExamQuestionsState state,
  ) async {
    if (state is ExamQuestionsSuccess && state.isOperating) return;

    final bool isCreatingExam = state is ExamQuestionsSuccess
        ? state.isCreatingExam
        : true;

    final bool hasUnsavedChanges = switch (state) {
      ExamQuestionsSuccess(
        :final questions,
        :final savedExamId,
        :final isCreatingExam,
        :final hasUnsavedChanges,
      ) =>
        isCreatingExam
            ? questions.isNotEmpty && savedExamId == null
            : hasUnsavedChanges,
      _ => false,
    };

    if (!hasUnsavedChanges) {
      Navigator.of(context).pop();
      return;
    }

    final ExamUnsavedAction? action = await showExamUnsavedChangesDialog(
      context,
    );

    if (!context.mounted || action == null) return;

    switch (action) {
      case ExamUnsavedAction.save:
        await saveExamQuestions(context, cubit, isCreatingExam: isCreatingExam);
      case ExamUnsavedAction.discard:
        Navigator.of(context).pop();
      case ExamUnsavedAction.resume:
        break;
    }
  }
}
