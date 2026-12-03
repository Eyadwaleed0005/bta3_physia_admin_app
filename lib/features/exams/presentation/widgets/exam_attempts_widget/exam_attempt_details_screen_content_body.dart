import 'package:bta3_physia_admin/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_attempt_model.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_manage_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_manage_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exams_state/exam_shimmer_skeleton.dart';
import 'package:bta3_physia_admin/features/students/data/models/dummy_students_data.dart';
import 'package:bta3_physia_admin/features/students/presentation/cubit/student_details_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_model.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:bta3_physia_admin/features/students/presentation/widgets/students_details_widgets/student_profile_card.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamAttemptDetailsScreenContentBody extends StatelessWidget {
  final ExamManageCubit cubit;
  final ExamManageState state;
  final String attemptId;

  const ExamAttemptDetailsScreenContentBody({
    super.key,
    required this.cubit,
    required this.state,
    required this.attemptId,
  });

  @override
  Widget build(BuildContext context) {
    if (state.status == ExamViewStatus.loading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Center(
            child: AppLoadingIndicator(
              color: ColorPalette.teal200,
              size: 18,
              title: 'جارٍ تحميل المحاولة',
            ),
          ),
          verticalSpace(24),
          ExamShimmer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const ExamSkeletonBox(height: 114, radius: 24),
                verticalSpace(16),
                const ExamSkeletonBox(height: 26),
                verticalSpace(12),
                const ExamSkeletonBox(height: 76, radius: 16),
                verticalSpace(18),
                const ExamSkeletonBox(height: 52),
                verticalSpace(10),
                const ExamSkeletonBox(height: 52),
                verticalSpace(10),
                const ExamSkeletonBox(height: 52),
              ],
            ),
          ),
        ],
      );
    }

    if (state.status == ExamViewStatus.failure) {
      return AppNoticeCard(
        title: 'تعذّر تحميل المحاولة',
        message:
            state.errorMessage ??
            'تحقق من الاتصال وأعد المحاولة لعرض تفاصيل المحاولة.',
        icon: Icons.cloud_off_rounded,
        footer: CustomButton(
          text: 'إعادة المحاولة',
          onPressed: cubit.retry,
          height: 48.h,
          background: ColorPalette.accent,
          foreground: ColorPalette.textPrimary,
          borderRadius: 24.r,
          textStyle: AppTextStyle.font14TextPrimaryBoldTajawal(),
        ),
      );
    }

    final ExamAttemptModel? attempt = state.attemptById(attemptId);
    final ExamModel? exam = state.exam;

    if (attempt == null || exam == null) {
      return const AppNoticeCard(
        title: 'تعذّر تحميل المحاولة',
        message: 'ارجع إلى المحاولات واختر المحاولة مرة أخرى.',
        icon: Icons.error_outline_rounded,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        BlocSelector<ExamManageCubit, ExamManageState, StudentModel?>(
          selector: (ExamManageState state) {
            final StudentModel? selected = state.attemptStudent;

            if (selected != null && selected.id == attempt.studentId) {
              return selected;
            }

            return DummyStudentsData.findById(attempt.studentId);
          },
          builder: (BuildContext context, StudentModel? student) {
            if (student == null) {
              return const AppNoticeCard(
                title: 'تعذّر تحميل الطالب',
                message: 'ارجع إلى المحاولات واختر المحاولة مرة أخرى.',
                icon: Icons.error_outline_rounded,
              );
            }

            return StudentProfileCard(student: student);
          },
        ),
        verticalSpace(16),
        Text(exam.title, style: AppTextStyle.font20TextLightBoldTajawal()),
        verticalSpace(12),
        AppInfoCard(
          title: attempt.detailsStatusTitle,
          text: attempt.detailsStatusMessage,
          color: ColorPalette.panelGlass,
        ),
        verticalSpace(18),
        CustomSecondaryButton(
          text: 'إعدادات الطالب',
          onPressed: () => _openStudentSettings(context, cubit, attempt),
          height: 52.h,
          backgroundColor: ColorPalette.panelGlass,
          borderColor: ColorPalette.fieldBorder,
          borderWidth: 1,
          borderRadius: 24.r,
          foregroundColor: ColorPalette.textLight,
          textStyle: AppTextStyle.font15TextLightBoldTajawal(),
        ),
        if (attempt.isCompleted) ...[
          verticalSpace(10),
          CustomSecondaryButton(
            text: 'سجل نتائج الطالب',
            onPressed: () => _openStudentResults(context, attempt),
            height: 52.h,
            backgroundColor: ColorPalette.panelGlass,
            borderColor: ColorPalette.fieldBorder,
            borderWidth: 1,
            borderRadius: 24.r,
            foregroundColor: ColorPalette.textLight,
            textStyle: AppTextStyle.font15TextLightBoldTajawal(),
          ),
        ],
        verticalSpace(10),
        CustomSecondaryButton(
          text: 'العودة للمحاولات',
          onPressed: () => Navigator.of(context).pop(),
          height: 52.h,
          backgroundColor: ColorPalette.panelGlass,
          borderColor: ColorPalette.fieldBorder,
          borderWidth: 1,
          borderRadius: 24.r,
          foregroundColor: ColorPalette.textLight,
          textStyle: AppTextStyle.font15TextLightBoldTajawal(),
        ),
      ],
    );
  }

  Future<void> _openStudentSettings(
    BuildContext context,
    ExamManageCubit cubit,
    ExamAttemptModel attempt,
  ) async {
    if (DummyStudentsData.findById(attempt.studentId) == null) {
      showAppToast(
        context,
        message: 'تعذّر العثور على حساب الطالب',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    final NavigatorState navigator = Navigator.of(context);

    await navigator.pushNamed(
      RouteNames.studentDetailsScreen,
      arguments: attempt.studentId,
    );

    if (!context.mounted) return;

    if (DummyStudentsData.findById(attempt.studentId) == null) {
      await cubit.refresh();

      if (!context.mounted) return;

      if (navigator.canPop()) navigator.pop();
      return;
    }

    // Account status (or other profile data) may have changed in the student
    // settings screen. Refresh only the profile snapshot; the page and the
    // attempt list are not rebuilt.
    cubit.refreshAttemptStudent(attempt.studentId);
  }

  Future<void> _openStudentResults(
    BuildContext context,
    ExamAttemptModel attempt,
  ) async {
    if (DummyStudentsData.findById(attempt.studentId) == null) {
      showAppToast(
        context,
        message: 'تعذّر العثور على سجل نتائج الطالب',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    final NavigatorState navigator = Navigator.of(context);
    final StudentDetailsCubit cubit = getIt<StudentDetailsCubit>()
      ..load(attempt.studentId);

    await navigator.pushNamed(
      RouteNames.studentResultsScreen,
      arguments: cubit,
    );

    await cubit.close();
  }
}
