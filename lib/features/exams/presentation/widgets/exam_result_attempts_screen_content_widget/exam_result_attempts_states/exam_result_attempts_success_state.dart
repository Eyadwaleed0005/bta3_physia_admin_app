import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/features/exams/domain/entities/exam_result_entity.dart';
import 'package:bta3_physia_admin/features/exams/domain/entities/exam_results_report_entity.dart';
import 'package:bta3_physia_admin/features/exams/presentation/args/exam_args.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_results_cubit.dart';
import 'package:flutter/material.dart';

class ExamResultAttemptsSuccessState extends StatelessWidget {
  const ExamResultAttemptsSuccessState({
    super.key,
    required this.cubit,
    required this.report,
  });

  final ExamResultsCubit cubit;
  final ExamResultsReportEntity report;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: report.results.length,
          separatorBuilder: (BuildContext context, int index) =>
              verticalSpace(10),
          itemBuilder: (BuildContext context, int index) {
            final ExamResultEntity result = report.results[index];

            return AppActionTile(
              icon: Icons.person_outline_rounded,
              title: result.studentName.trim().isEmpty
                  ? 'طالب'
                  : result.studentName,
              subtitle: result.listStatusLabel,
              onTap: () => Navigator.of(context).pushNamed(
                RouteNames.examAttemptDetailsScreen,
                arguments: ExamAttemptDetailsArgs(
                  cubit: cubit,
                  attemptId: result.resultId,
                ),
              ),
            );
          },
        ),
        verticalSpace(16),
        const AppInfoCard(
          color: ColorPalette.panelGlass,
          title: 'قفل الدخول لا يقطع المحاولة',
          text: 'الوقت محسوب من بدء كل طالب.',
        ),
      ],
    );
  }
}
