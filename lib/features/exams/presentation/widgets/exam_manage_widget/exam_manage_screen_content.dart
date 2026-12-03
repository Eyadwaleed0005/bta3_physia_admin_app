import 'package:bta3_physia_admin/app/routes/app_images_routes.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_model.dart';
import 'package:bta3_physia_admin/features/exams/presentation/args/exam_args.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_manage_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_manage_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_dialogs/exam_dialogs.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_manage_widget/exam_manage_state/exams_manage_failure_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_manage_widget/exam_manage_state/exams_manage_loading_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_manage_widget/exam_status_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamManageScreenContent extends StatelessWidget {
  const ExamManageScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExamManageCubit, ExamManageState>(
      buildWhen: (ExamManageState previous, ExamManageState current) =>
          previous.status != current.status ||
          previous.exam != current.exam ||
          previous.attempts != current.attempts ||
          previous.isBusy != current.isBusy ||
          previous.errorMessage != current.errorMessage,
      builder: (BuildContext context, ExamManageState state) {
        final ExamManageCubit cubit = context.read<ExamManageCubit>();

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: CustomScreenHeader(
                title: 'إدارة الامتحان',
                subtitle: 'النشر والمحاولات وحالة الاستقبال',
                onBack: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 28.h),
                child: _buildBody(context, cubit, state),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    ExamManageCubit cubit,
    ExamManageState state,
  ) {
    if (state.status == ExamViewStatus.loading) {
      return const ExamsManageLoadingState();
    }

    if (state.status == ExamViewStatus.failure) {
      return ExamsManageFailureState(cubit: cubit);
    }

    final ExamModel? exam = state.exam;

    if (exam == null) {
      return const AppNoticeCard(
        title: 'تعذّر تحميل الامتحان',
        message: 'ارجع إلى قائمة الامتحانات واختر الامتحان مرة أخرى.',
        icon: Icons.error_outline_rounded,
      );
    }

    final bool isBusy = state.isBusy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(exam.title, style: AppTextStyle.font20TextLightBoldTajawal()),
        verticalSpace(14),
        ExamStatusCard(
          exam: exam,
          runningAttemptsCount: state.runningAttemptsCount,
        ),
        verticalSpace(14),
        AppActionTile(
          icon: Icons.person_2_outlined,
          title: 'تعديل الامتحان والأسئلة',
          subtitle: state.canEdit
              ? 'متاح قبل أول محاولة فقط'
              : 'مقفل بعد بدء المحاولات',
          onTap: isBusy ? () {} : () => _edit(context, cubit, state),
        ),
        verticalSpace(10),
        AppActionTile(
          svgPath: AppImage().blueChart,
          title: 'المحاولات والطلاب',
          subtitle: 'عرض المحاولات الجارية والمكتملة',
          onTap: isBusy ? () {} : () => _openAttempts(context, cubit),
        ),
        verticalSpace(16),
        if (state.isPublished)
          CustomButton(
            text: 'إلغاء نشر الامتحان',
            onPressed: isBusy
                ? null
                : () => _togglePublish(context, cubit, state),
            height: 52.h,
            background: ColorPalette.accent,
            borderRadius: 30.r,
            foreground: ColorPalette.textPrimary,
            textStyle: AppTextStyle.font16TextLightBoldTajawal(),
          )
        else
          CustomButton(
            text: 'نشر الامتحان',
            onPressed: isBusy
                ? null
                : () => _togglePublish(context, cubit, state),
            height: 52.h,
            background: ColorPalette.accent,
            foreground: ColorPalette.textPrimary,
            borderRadius: 30.r,
            textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
          ),
        verticalSpace(10),
        CustomSecondaryButton(
          text: 'حذف الامتحان',
          onPressed: isBusy ? null : () => _delete(context, cubit, state),
          height: 52.h,
          backgroundColor: ColorPalette.panelGlass,
          borderColor: ColorPalette.fieldBorder,
          borderWidth: 1,
          borderRadius: 30.r,
          foregroundColor: ColorPalette.textLight,
          textStyle: AppTextStyle.font16TextLightBoldTajawal(),
        ),
      ],
    );
  }

  Future<void> _edit(
    BuildContext context,
    ExamManageCubit cubit,
    ExamManageState state,
  ) async {
    final ExamModel? exam = state.exam;

    if (exam == null) return;

    if (!state.canEdit) {
      await showExamEditBlockedDialog(context);
      return;
    }

    await Navigator.of(context).pushNamed(
      RouteNames.examCreateScreen,
      arguments: ExamSettingsArgs(examId: exam.id, comeFromManage: true),
    );

    if (!context.mounted) return;

    await cubit.refresh();
  }

  void _openAttempts(BuildContext context, ExamManageCubit cubit) {
    Navigator.of(context)
        .pushNamed(RouteNames.examAttemptsScreen, arguments: cubit);
  }

  Future<void> _togglePublish(
    BuildContext context,
    ExamManageCubit cubit,
    ExamManageState state,
  ) async {
    final ExamModel? exam = state.exam;

    if (exam == null) return;

    final bool publish = !state.isPublished;
    final bool confirmed = publish
        ? await showExamPublishConfirmDialog(context, examTitle: exam.title)
        : await showExamUnpublishConfirmDialog(context, examTitle: exam.title);

    if (!confirmed || !context.mounted) return;

    final ExamPublishOutcome outcome = await cubit.setPublished(publish);

    if (!context.mounted) return;

    switch (outcome) {
      case ExamPublishOutcome.updated:
        showAppToast(
          context,
          message: publish ? 'تم نشر الامتحان' : 'تم إلغاء نشر الامتحان',
        );
      case ExamPublishOutcome.invalidContent:
        await showExamValidationDialog(context);
      case ExamPublishOutcome.failure:
        await showExamSaveErrorDialog(
          context,
          message: cubit.state.errorMessage,
        );
    }
  }

  Future<void> _delete(
    BuildContext context,
    ExamManageCubit cubit,
    ExamManageState state,
  ) async {
    final ExamModel? exam = state.exam;

    if (exam == null) return;

    if (!state.canDelete) {
      await showExamDeleteBlockedDialog(context);
      return;
    }

    final bool confirmed = await showExamDeleteConfirmDialog(
      context,
      examTitle: exam.title,
    );

    if (!confirmed || !context.mounted) return;

    final ExamDeleteOutcome outcome = await cubit.deleteExam();

    if (!context.mounted) return;

    switch (outcome) {
      case ExamDeleteOutcome.deleted:
        showAppToast(context, message: 'تم حذف الامتحان ونتائجه');
        Navigator.of(context).pop();
      case ExamDeleteOutcome.blockedByRunningAttempt:
        await showExamDeleteBlockedDialog(context);
      case ExamDeleteOutcome.failure:
        showAppToast(
          context,
          message:
              cubit.state.errorMessage ?? 'تعذّر حذف الامتحان، حاول مرة أخرى',
          icon: Icons.error_outline_rounded,
        );
    }
  }
}
