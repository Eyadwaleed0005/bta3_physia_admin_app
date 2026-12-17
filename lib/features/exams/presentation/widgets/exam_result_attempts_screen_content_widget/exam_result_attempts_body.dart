import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_results_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_results_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_result_attempts_screen_content_widget/exam_result_attempts_states/exam_result_attempts_empty_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_result_attempts_screen_content_widget/exam_result_attempts_states/exam_result_attempts_failure_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_result_attempts_screen_content_widget/exam_result_attempts_states/exam_result_attempts_loading_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_result_attempts_screen_content_widget/exam_result_attempts_states/exam_result_attempts_success_state.dart';
import 'package:flutter/material.dart';

class ExamResultAttemptsBody extends StatelessWidget {
  const ExamResultAttemptsBody({
    super.key,
    required this.cubit,
    required this.state,
  });

  final ExamResultsCubit cubit;
  final ExamResultsState state;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      ExamResultsInitial() ||
      ExamResultsLoading() => const ExamResultAttemptsLoadingState(),
      ExamResultsError(:final error) => ExamResultAttemptsFailureState(
        message: error.message,
        onRetry: cubit.retry,
      ),
      ExamResultsEmpty() => const ExamResultAttemptsEmptyState(),
      ExamResultsSuccess(:final report) => ExamResultAttemptsSuccessState(
        cubit: cubit,
        report: report,
      ),
      _ => const ExamResultAttemptsEmptyState(
        title: 'تعذّر تحميل المحاولات',
        message: 'ارجع إلى إدارة الامتحان وحاول مرة أخرى.',
        icon: Icons.error_outline_rounded,
      ),
    };
  }
}
