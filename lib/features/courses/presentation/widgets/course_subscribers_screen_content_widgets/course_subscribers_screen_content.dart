import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_subscription_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_subscription_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_dialogs/course_dialogs.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_subscribers_screen_content_widgets/course_subscribers_body.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseSubscribersScreenContent extends StatelessWidget {
  const CourseSubscribersScreenContent({super.key});

  static const double _bottomContentInset = 24;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseSubscriptionCubit, CourseSubscriptionState>(
      builder: (BuildContext context, CourseSubscriptionState state) {
        final CourseSubscriptionCubit cubit = context
            .read<CourseSubscriptionCubit>();

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: CustomScreenHeader(
                title: 'المشتركون الحاليون',
                subtitle: state.course?.name ?? 'إدارة الكورسات والاشتراكات',
                onBack: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  20.w,
                  8.h,
                  20.w,
                  _bottomContentInset.h,
                ),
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
    CourseSubscriptionCubit cubit,
    CourseSubscriptionState state,
  ) {
    final CourseEntity? course = state.course;

    if (state.status == CourseSubscriptionStatus.failure && course == null) {
      return AppNoticeCard(
        title: 'تعذّر تحميل المشتركين',
        message: state.errorMessage ?? 'يمكنك إعادة المحاولة.',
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

    if (course == null) {
      return const Center(
        child: AppLoadingIndicator(
          color: ColorPalette.teal200,
          size: 18,
          title: 'جارٍ تحميل المشتركين',
        ),
      );
    }

    return CourseSubscribersBody(
      course: course,
      studentById: state.studentById,
      gradeLabelOf: state.gradeLabelOf,
      onOpenSearch: () => _openSearch(context, cubit),
      onUnenroll: (String studentId) => _unenroll(context, cubit, studentId),
    );
  }

  Future<void> _openSearch(
    BuildContext context,
    CourseSubscriptionCubit cubit,
  ) async {
    final StudentEntity? student = await showCourseSubscriberSearchDialog(
      context,
    );

    if (student == null || !context.mounted) return;

    final CourseEnrollmentOutcome outcome = await cubit.enroll(student);

    if (!context.mounted) return;

    switch (outcome) {
      case CourseEnrollmentOutcome.enrolled:
        showAppToast(context, message: 'تم تفعيل اشتراك الطالب');
      case CourseEnrollmentOutcome.gradeMismatch:
        await showCourseEnrollmentMismatchDialog(
          context,
          courseGradeLabel: cubit.state.gradeLabel,
          studentGradeLabel: cubit.state.gradeLabelOf(student.gradeId),
        );
      case CourseEnrollmentOutcome.alreadySubscribed:
        showAppToast(context, message: 'الطالب مشترك بالفعل في هذا الكورس');
      case CourseEnrollmentOutcome.failure:
        showAppToast(
          context,
          message: cubit.state.errorMessage ?? 'تعذّر تفعيل الاشتراك',
          icon: Icons.error_outline_rounded,
        );
    }
  }

  Future<void> _unenroll(
    BuildContext context,
    CourseSubscriptionCubit cubit,
    String studentId,
  ) async {
    final StudentEntity? student = cubit.state.studentById(studentId);

    final bool confirmed = await showCourseUnenrollDialog(
      context,
      studentName: student?.name ?? studentId,
    );

    if (!confirmed || !context.mounted) return;

    final bool updated = await cubit.unenroll(studentId);

    if (!context.mounted) return;

    if (updated) {
      showAppToast(context, message: 'تم إلغاء اشتراك الطالب');
    } else {
      showAppToast(
        context,
        message: cubit.state.errorMessage ?? 'تعذّر تحديث الاشتراك',
        icon: Icons.error_outline_rounded,
      );
    }
  }
}
