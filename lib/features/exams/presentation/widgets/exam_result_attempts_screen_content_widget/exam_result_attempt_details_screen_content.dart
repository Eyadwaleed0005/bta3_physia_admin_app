import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_results_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_results_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_result_attempts_screen_content_widget/exam_result_attempt_details_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamResultAttemptDetailsScreenContent extends StatelessWidget {
  const ExamResultAttemptDetailsScreenContent({
    super.key,
    required this.attemptId,
  });

  final String attemptId;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          child: CustomScreenHeader(
            title: 'تفاصيل المحاولة',
            subtitle: 'الطالب وحالة التسليم',
            onBack: () => Navigator.of(context).pop(),
          ),
        ),
        Expanded(
          child: BlocBuilder<ExamResultsCubit, ExamResultsState>(
            builder: (BuildContext context, ExamResultsState state) {
              final ExamResultsCubit cubit = context.read<ExamResultsCubit>();

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 28.h),
                child: ExamResultAttemptDetailsScreenContentBody(
                  cubit: cubit,
                  state: state,
                  attemptId: attemptId,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
