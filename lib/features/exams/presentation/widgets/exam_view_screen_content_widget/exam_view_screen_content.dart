import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/constant/main_navigation_tabs.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_search_bar.dart';
import 'package:bta3_physia_admin/features/exams/domain/entities/exam_entity.dart';
import 'package:bta3_physia_admin/features/exams/presentation/args/exam_args.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/view_exams_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/view_exams_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_dialogs/exam_dialogs.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exams_state/exams_empty_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exams_state/exams_failure_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exams_state/exams_loading_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exams_state/exams_success_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_view_screen_content_widget/exam_view_filters.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/main_navigation/presentation/cubit/bottom_navigation_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamViewScreenContent extends StatefulWidget {
  const ExamViewScreenContent({super.key});

  @override
  State<ExamViewScreenContent> createState() => _ExamViewScreenContentState();
}

class _ExamViewScreenContentState extends State<ExamViewScreenContent> {
  static const double _bottomContentInset = 128;

  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final BottomNavigationCubit navigationCubit = context
        .read<BottomNavigationCubit>();

    return BlocBuilder<ViewExamsCubit, ViewExamsState>(
      builder: (BuildContext context, ViewExamsState state) {
        final ViewExamsCubit cubit = context.read<ViewExamsCubit>();
        final bool hasFilters =
            state is ViewExamsSuccess || state is ViewExamsEmpty;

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
                    if (hasFilters) ...[
                      CustomButton(
                        text: '+ إنشاء امتحان',
                        onPressed: () => _openCreateExam(context, cubit),
                        height: 52.h,
                        background: ColorPalette.accent,
                        foreground: ColorPalette.textPrimary,
                        borderRadius: 24.r,
                        textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
                      ),
                      verticalSpace(12),
                      CustomSearchBar(
                        controller: _searchController,
                        hintText: 'ابحث باسم الامتحان',
                        onChanged: cubit.searchExams,
                      ),
                      verticalSpace(12),
                      ExamViewFilters(
                        cubit: cubit,
                        state: state,
                        onPickGrade: () => _pickGrade(context, cubit, state),
                        onPickStatus: () => _pickStatus(context, cubit),
                      ),
                      verticalSpace(16),
                    ],
                    if (state is ViewExamsLoading) const ExamsLoadingState(),
                    if (state is ViewExamsError)
                      ExamsFailureState(
                        message: state.error.message,
                        onRetry: cubit.retry,
                      ),
                    if (state is ViewExamsEmpty) ExamsEmptyState(),
                    if (state is ViewExamsSuccess)
                      ExamsSuccessState(
                        exams: state.exams,
                        onExamTap: (ExamEntity exam) =>
                            _openManage(context, cubit, exam),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickGrade(
    BuildContext context,
    ViewExamsCubit cubit,
    ViewExamsState state,
  ) async {
    final List<GradeEntity> grades = switch (state) {
      ViewExamsSuccess(:final grades) => grades,
      ViewExamsEmpty(:final grades) => grades,
      _ => const <GradeEntity>[],
    };

    final String? gradeId = await showExamGradeDialog(
      context,
      grades: grades,
      selectedGradeId: cubit.selectedGradeId,
      allowAll: true,
    );

    if (gradeId == null || !context.mounted) return;

    cubit.selectGrade(gradeId);
  }

  Future<void> _pickStatus(BuildContext context, ViewExamsCubit cubit) async {
    final ExamStatusFilterChoice? choice = await showExamStatusFilterDialog(
      context,
      selectedStatus: cubit.selectedStatus,
    );

    if (choice == null || !context.mounted) return;

    cubit.selectStatus(switch (choice) {
      ExamStatusFilterChoice.all => null,
      ExamStatusFilterChoice.unpublished => ExamStatus.unpublished,
      ExamStatusFilterChoice.published => ExamStatus.published,
      ExamStatusFilterChoice.ended => ExamStatus.ended,
    });
  }

  Future<void> _openCreateExam(
    BuildContext context,
    ViewExamsCubit cubit, {
    String? examId,
  }) async {
    await Navigator.of(context).pushNamed(
      RouteNames.examCreateScreen,
      arguments: ExamSettingsArgs(examId: examId),
    );

    if (!context.mounted) return;

    await cubit.refreshData();
  }

  Future<void> _openManage(
    BuildContext context,
    ViewExamsCubit cubit,
    ExamEntity exam,
  ) async {
    await Navigator.of(context)
        .pushNamed(RouteNames.examManageScreen, arguments: exam.examId);

    if (!context.mounted) return;

    await cubit.refreshData();
  }
}
