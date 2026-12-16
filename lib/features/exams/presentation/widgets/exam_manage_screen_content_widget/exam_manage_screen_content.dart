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
import 'package:bta3_physia_admin/features/exams/domain/entities/exam_entity.dart';
import 'package:bta3_physia_admin/features/exams/presentation/args/exam_args.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/edit_exam_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/edit_exam_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_dialogs/exam_dialogs.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_manage_screen_content_widget/exam_manage_state/exams_manage_failure_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_manage_screen_content_widget/exam_manage_state/exams_manage_loading_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_manage_screen_content_widget/exam_info_card.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_manage_screen_content_widget/exam_status_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamManageScreenContent extends StatelessWidget {
  const ExamManageScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EditExamCubit, EditExamState>(
      builder: (BuildContext context, EditExamState state) {
        final EditExamCubit cubit = context.read<EditExamCubit>();
        final bool isBusy = state is EditExamReady && state.isOperating;

        return PopScope(
          canPop: !isBusy,
          child: AbsorbPointer(
            absorbing: isBusy,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 12.h,
                  ),
                  child: CustomScreenHeader(
                    title: 'إدارة الامتحان',
                    subtitle: 'النشر والمحاولات وحالة الاستقبال',
                    onBack: isBusy ? () {} : () => Navigator.of(context).pop(),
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
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    EditExamCubit cubit,
    EditExamState state,
  ) {
    if (state is EditExamLoading) {
      return const ExamsManageLoadingState();
    }

    if (state is EditExamError) {
      return ExamsManageFailureState(
        message: state.error.message,
        onRetry: cubit.retry,
      );
    }

    if (state is! EditExamReady) {
      return const AppNoticeCard(
        title: 'تعذّر تحميل الامتحان',
        message: 'ارجع إلى قائمة الامتحانات واختر الامتحان مرة أخرى.',
        icon: Icons.error_outline_rounded,
      );
    }

    final ExamEntity exam = state.exam;
    final bool isBusy = state.isOperating;
    final bool canEdit = exam.canEditSettings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          exam.displayName,
          style: AppTextStyle.font20TextLightBoldTajawal(),
        ),
        verticalSpace(14),
        ExamStatusCard(exam: exam),
        verticalSpace(14),
        ExamInfoCard(exam: exam, grades: state.grades),
        verticalSpace(14),
        AppActionTile(
          icon: Icons.person_2_outlined,
          title: 'تعديل الامتحان والأسئلة',
          subtitle: canEdit
              ? 'متاح قبل أول محاولة فقط'
              : 'مقفل بعد بدء المحاولات',
          onTap: isBusy ? () {} : () => _edit(context, cubit, exam),
        ),
        verticalSpace(10),
        AppActionTile(
          svgPath: AppImage().blueChart,
          title: 'المحاولات والطلاب',
          subtitle: exam.isEnded
              ? 'عرض المحاولات الجارية والمكتملة'
              : 'أغلق الامتحان أولًا لعرض النتائج',
          onTap: isBusy ? () {} : () => _openAttempts(context, exam),
        ),
        if (!exam.isEnded) ...[
          verticalSpace(16),
          CustomButton(
            text: exam.isPublished ? 'إلغاء نشر الامتحان' : 'نشر الامتحان',
            onPressed: isBusy
                ? null
                : () => _togglePublish(context, cubit, exam),
            height: 52.h,
            background: ColorPalette.accent,
            borderRadius: 30.r,
            foreground: ColorPalette.textPrimary,
            textStyle: AppTextStyle.font16TextLightBoldTajawal(),
          ),
          if (state.canClose) ...[
            verticalSpace(10),
            CustomSecondaryButton(
              text: 'إنهاء الامتحان',
              onPressed: isBusy ? null : () => _closeExam(context, cubit, exam),
              height: 52.h,
              backgroundColor: ColorPalette.panelGlass,
              borderColor: ColorPalette.fieldBorder,
              borderWidth: 1,
              borderRadius: 30.r,
              foregroundColor: ColorPalette.textLight,
              textStyle: AppTextStyle.font16TextLightBoldTajawal(),
            ),
          ],
        ],
        verticalSpace(10),
        CustomSecondaryButton(
          text: 'حذف الامتحان',
          onPressed: isBusy ? null : () => _delete(context, cubit, exam),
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
    EditExamCubit cubit,
    ExamEntity exam,
  ) async {
    if (!exam.canEditSettings) {
      await showExamEditBlockedDialog(context);
      return;
    }

    await Navigator.of(context).pushNamed(
      RouteNames.examEditScreen,
      arguments: ExamSettingsArgs(examId: exam.examId),
    );

    if (!context.mounted) return;

    await cubit.initialize();
  }

  void _openAttempts(BuildContext context, ExamEntity exam) {
    Navigator.of(context)
        .pushNamed(RouteNames.examAttemptsScreen, arguments: exam.examId);
  }

  Future<void> _togglePublish(
    BuildContext context,
    EditExamCubit cubit,
    ExamEntity exam,
  ) async {
    final bool publish = !exam.isPublished;

    if (publish && !exam.canPublish) {
      await showExamValidationDialog(context);
      return;
    }

    final bool confirmed = publish
        ? await showExamPublishConfirmDialog(
            context,
            examTitle: exam.displayName,
          )
        : await showExamUnpublishConfirmDialog(
            context,
            examTitle: exam.displayName,
          );

    if (!confirmed || !context.mounted) return;

    await cubit.saveChanges(
      examName: exam.examName,
      gradeId: exam.gradeId,
      durationMinutes: exam.durationMinutes,
      isPublished: publish,
    );

    if (!context.mounted) return;

    _handleShowAppToast(
      context,
      cubit,
      successMessage: publish ? 'تم نشر الامتحان' : 'تم إلغاء نشر الامتحان',
    );
  }

  Future<void> _closeExam(
    BuildContext context,
    EditExamCubit cubit,
    ExamEntity exam,
  ) async {
    final bool confirmed = await showExamCloseConfirmDialog(
      context,
      examTitle: exam.displayName,
    );

    if (!confirmed || !context.mounted) return;

    await cubit.closeExam();

    if (!context.mounted) return;

    _handleShowAppToast(context, cubit, successMessage: 'تم إنهاء الامتحان');
  }

  Future<void> _delete(
    BuildContext context,
    EditExamCubit cubit,
    ExamEntity exam,
  ) async {
    if (!exam.isEnded && exam.hasStartedAttempts) {
      await showExamDeleteBlockedDialog(context);
      return;
    }

    final bool confirmed = await showExamDeleteConfirmDialog(
      context,
      examTitle: exam.displayName,
    );

    if (!confirmed || !context.mounted) return;

    await cubit.deleteExam();

    if (!context.mounted) return;

    _handleShowAppToast(
      context,
      cubit,
      successMessage: 'تم حذف الامتحان ونتائجه',
    );
  }

  void _handleShowAppToast(
    BuildContext context,
    EditExamCubit cubit, {
    required String successMessage,
  }) {
    if (!context.mounted) return;

    final EditExamState current = cubit.state;

    if (current is! EditExamReady) return;

    if (current.operationSucceeded) {
      showAppToast(context, message: successMessage);
      Navigator.of(context).pop(true);
      return;
    }

    final error = current.operationError;

    if (error != null) {
      showExamSaveErrorDialog(context, message: error.message);
    }
  }
}
