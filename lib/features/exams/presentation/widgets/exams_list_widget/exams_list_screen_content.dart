import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/constant/main_navigation_tabs.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_model.dart';
import 'package:bta3_physia_admin/features/exams/presentation/args/exam_args.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exams_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exams_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exams_state/exams_empty_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exams_state/exams_failure_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exams_state/exams_loading_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exams_state/exams_success_state.dart';
import 'package:bta3_physia_admin/features/main_navigation/presentation/cubit/bottom_navigation_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamsListScreenContent extends StatelessWidget {
  const ExamsListScreenContent({super.key});

  static const double _bottomContentInset = 128;

  @override
  Widget build(BuildContext context) {
    final BottomNavigationCubit navigationCubit = context
        .read<BottomNavigationCubit>();

    return BlocBuilder<ExamsCubit, ExamsState>(
      builder: (BuildContext context, ExamsState state) {
        final ExamsCubit cubit = context.read<ExamsCubit>();

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: CustomScreenHeader(
                title: 'الامتحانات العامة',
                subtitle: 'متاحة للصف دون شراء كورس',
                onBack: () =>
                    navigationCubit.changeIndex(MainNavigationTabs.home),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  20.w,
                  4.h,
                  20.w,
                  _bottomContentInset.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (state.status != ExamsStatus.failure &&
                        state.status != ExamsStatus.loading) ...[
                      CustomButton(
                        text: '+ إنشاء امتحان',
                        onPressed: () => _openSettings(context, cubit),
                        height: 52.h,
                        background: ColorPalette.accent,
                        foreground: ColorPalette.textPrimary,
                        borderRadius: 24.r,
                        textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
                      ),
                      verticalSpace(16),
                    ],
                    _buildBody(context, cubit, state),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, ExamsCubit cubit, ExamsState state) {
    switch (state.status) {
      case ExamsStatus.loading:
        return const ExamsLoadingState();

      case ExamsStatus.failure:
        return ExamsFailureState(
          message:
              state.errorMessage ??
              'تعذّر تحميل الامتحانات. تحقق من الاتصال وأعد المحاولة.',
          onRetry: cubit.retry,
        );

      case ExamsStatus.empty:
        return const ExamsEmptyState();

      case ExamsStatus.success:
        return ExamsSuccessState(
          exams: state.exams,
          onExamTap: (ExamModel exam) => _openManage(context, cubit, exam),
        );
    }
  }

  Future<void> _openSettings(
    BuildContext context,
    ExamsCubit cubit, {
    String? examId,
  }) async {
    await Navigator.of(context).pushNamed(
      RouteNames.examCreateScreen,
      arguments: ExamSettingsArgs(examId: examId),
    );

    if (!context.mounted) return;

    await cubit.refresh();
  }

  Future<void> _openManage(
    BuildContext context,
    ExamsCubit cubit,
    ExamModel exam,
  ) async {
    await Navigator.of(context)
        .pushNamed(RouteNames.examManageScreen, arguments: exam.id);

    if (!context.mounted) return;

    await cubit.refresh();
  }
}
