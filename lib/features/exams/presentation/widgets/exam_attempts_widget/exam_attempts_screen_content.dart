import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_attempt_model.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_model.dart';
import 'package:bta3_physia_admin/features/exams/presentation/args/exam_args.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_manage_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_manage_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exams_state/exam_shimmer_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamAttemptsScreenContent extends StatelessWidget {
  const ExamAttemptsScreenContent({super.key});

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
                title: 'محاولات الامتحان',
                subtitle: 'الطلاب والمحاولات الجارية والمكتملة',
                onBack: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 28.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildBody(context, cubit, state),

                    verticalSpace(16),
                    CustomSecondaryButton(
                      text: 'العودة لإدارة الامتحان',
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
                ),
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
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Center(
            child: AppLoadingIndicator(
              color: ColorPalette.teal200,
              size: 18,
              title: 'جارٍ تحميل المحاولات',
            ),
          ),
          verticalSpace(24),
          ExamShimmer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const ExamSkeletonBox(height: 62),
                verticalSpace(10),
                const ExamSkeletonBox(height: 62),
                verticalSpace(16),
                const ExamSkeletonBox(height: 118, radius: 24),
              ],
            ),
          ),
        ],
      );
    }

    if (state.status == ExamViewStatus.failure) {
      return AppNoticeCard(
        title: 'تعذّر تحميل المحاولات',
        message:
            state.errorMessage ??
            'تحقق من الاتصال وأعد المحاولة لعرض محاولات الطلاب.',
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

    if (!state.hasAttempts) {
      return const AppNoticeCard(
        title: 'لم تبدأ محاولات بعد',
        message: 'لا توجد محاولات لهذا الامتحان. يمكنك تعديل الأسئلة قبل بدء أول محاولة.',
        icon: Icons.groups_outlined,
      );
    }

    final ExamModel? exam = state.exam;

    if (exam == null) {
      return const AppNoticeCard(
        title: 'تعذّر تحميل المحاولات',
        message: 'ارجع إلى إدارة الامتحان وحاول مرة أخرى.',
        icon: Icons.error_outline_rounded,
      );
    }

    return Column(
      children: [
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: state.attempts.length,
          separatorBuilder: (BuildContext context, int index) =>
              verticalSpace(10),
          itemBuilder: (BuildContext context, int index) {
            final ExamAttemptModel attempt = state.attempts[index];

            return AppActionTile(
              icon: Icons.person_outline_rounded,
              title: attempt.studentName,
              subtitle: attempt.listStatusLabel,
              onTap: () => Navigator.of(context).pushNamed(
                RouteNames.examAttemptDetailsScreen,
                arguments: ExamAttemptDetailsArgs(
                  cubit: cubit,
                  attemptId: attempt.id,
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
