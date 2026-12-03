import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_create_widget/exam_create_form.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_create_widget/exam_create_state/exams_create_failure_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_create_widget/exam_create_state/exams_create_loading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExamCreateScreenContent extends StatelessWidget {
  final bool comeFromManage;
  const ExamCreateScreenContent({super.key, this.comeFromManage = false});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExamQuestionsCubit, ExamQuestionsState>(
      builder: (BuildContext context, ExamQuestionsState state) {
        final ExamQuestionsCubit cubit = context.read<ExamQuestionsCubit>();

        if (state.status == ExamQuestionsStatus.loading) {
          return ExamsCreateLoadingState();
        }

        if (state.status == ExamQuestionsStatus.failure) {
          return ExamsCreateFailureState(
            cubit: cubit,
            onRetry: () {
              final String? examId = state.examId;

              if (examId != null) cubit.beginEdit(examId);
            },
          );
        }

        return ExamCreateForm(
          key: ValueKey<String>(state.examId ?? 'new_exam'),
          comeFromManage: comeFromManage,
        );
      },
    );
  }
}
