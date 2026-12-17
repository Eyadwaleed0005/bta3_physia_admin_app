import 'package:bta3_physia_admin/features/exams/domain/entities/exam_result_entity.dart';
import 'package:bta3_physia_admin/features/exams/domain/entities/exam_results_report_entity.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_results_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_results_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_result_attempts_screen_content_widget/exam_result_attempts_states/exam_result_attempt_details_success_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_result_attempts_screen_content_widget/exam_result_attempts_states/exam_result_attempts_empty_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_result_attempts_screen_content_widget/exam_result_attempts_states/exam_result_attempts_failure_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_result_attempts_screen_content_widget/exam_result_attempts_states/exam_result_attempts_loading_state.dart';
import 'package:flutter/material.dart';

class ExamResultAttemptDetailsScreenContentBody extends StatelessWidget {
  const ExamResultAttemptDetailsScreenContentBody({
    super.key,
    required this.cubit,
    required this.state,
    required this.attemptId,
  });

  final ExamResultsCubit cubit;
  final ExamResultsState state;
  final String attemptId;

  @override
  Widget build(BuildContext context) {
    final ExamResultsState currentState = state;

    if (currentState is ExamResultsInitial ||
        currentState is ExamResultsLoading) {
      return const ExamResultAttemptsLoadingState(title: 'جارٍ تحميل المحاولة');
    }

    if (currentState is ExamResultsError) {
      return ExamResultAttemptsFailureState(
        title: 'تعذّر تحميل المحاولة',
        message: currentState.error.message,
        onRetry: cubit.retry,
      );
    }

    if (currentState is! ExamResultsSuccess) {
      return const ExamResultAttemptsEmptyState(
        title: 'تعذّر تحميل المحاولة',
        message: 'ارجع إلى المحاولات واختر المحاولة مرة أخرى.',
        icon: Icons.error_outline_rounded,
      );
    }

    final ExamResultsReportEntity report = currentState.report;
    final ExamResultEntity? result = _findResult(report);

    if (result == null) {
      return const ExamResultAttemptsEmptyState(
        title: 'تعذّر تحميل المحاولة',
        message: 'ارجع إلى المحاولات واختر المحاولة مرة أخرى.',
        icon: Icons.error_outline_rounded,
      );
    }

    return ExamResultAttemptDetailsSuccessState(
      cubit: cubit,
      report: report,
      result: result,
    );
  }

  ExamResultEntity? _findResult(ExamResultsReportEntity report) {
    for (final ExamResultEntity result in report.results) {
      if (result.resultId == attemptId) {
        return result;
      }
    }

    return null;
  }
}
