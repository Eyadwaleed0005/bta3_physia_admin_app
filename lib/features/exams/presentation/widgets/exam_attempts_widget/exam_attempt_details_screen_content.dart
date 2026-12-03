import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_manage_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_manage_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_attempts_widget/exam_attempt_details_screen_content_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamAttemptDetailsScreenContent extends StatelessWidget {
  const ExamAttemptDetailsScreenContent({super.key, required this.attemptId});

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
          child: BlocBuilder<ExamManageCubit, ExamManageState>(
            buildWhen: (ExamManageState previous, ExamManageState current) =>
                previous.status != current.status ||
                previous.exam != current.exam ||
                previous.attempts != current.attempts ||
                previous.isBusy != current.isBusy ||
                previous.errorMessage != current.errorMessage,
            builder: (BuildContext context, ExamManageState state) {
              final ExamManageCubit cubit = context.read<ExamManageCubit>();

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 28.h),
                child: ExamAttemptDetailsScreenContentBody(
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
