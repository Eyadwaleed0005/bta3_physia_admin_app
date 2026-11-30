import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_details_content_widgets/course_subscribers_screen_content_widgets/course_subscriber_search_dialog.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_details_content_widgets/course_subscribers_screen_content_widgets/course_subscribers_body.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_dialogs/course_dialogs.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseSubscribersScreenContent extends StatelessWidget {
  const CourseSubscribersScreenContent({super.key});

  static const double _bottomContentInset = 24;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseDetailsCubit, CourseDetailsState>(
      builder: (BuildContext context, CourseDetailsState state) {
        final CourseDetailsCubit cubit = context.read<CourseDetailsCubit>();
        final CourseModel? course = state.selectedCourse;

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: CustomScreenHeader(
                title: 'المشتركون الحاليون',
                subtitle: course?.title ?? 'إدارة الكورسات والاشتراكات',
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
                child: CourseSubscribersBody(
                  course: course!,
                  onOpenSearch: () => _openSearch(context),
                  onToggleSubscriber: (CourseSubscriberModel subscriber) =>
                      _toggleSubscriber(context, cubit, subscriber),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openSearch(BuildContext context) async {
    final CourseDetailsCubit cubit = context.read<CourseDetailsCubit>();
    final StudentModel? student = await showCourseSubscriberSearchDialog(
      context,
    );

    if (student == null || !context.mounted) return;

    final CourseModel? course = cubit.state.selectedCourse;
    final EnrollmentOutcome outcome = await cubit.enroll(student);

    if (!context.mounted) return;

    switch (outcome) {
      case EnrollmentOutcome.enrolled:
        showAppToast(context, message: 'تم تفعيل اشتراك الطالب');
      case EnrollmentOutcome.gradeMismatch:
        await showCourseEnrollmentMismatchDialog(
          context,
          courseGradeLabel: course?.gradeLabel ?? 'الصف الدراسي',
          studentGradeLabel: student.gradeLabel,
        );
      case EnrollmentOutcome.alreadySubscribed:
        showAppToast(context, message: 'الطالب مشترك بالفعل في هذا الكورس');
      case EnrollmentOutcome.failure:
        showAppToast(
          context,
          message: cubit.state.courseErrorMessage ?? 'تعذّر تفعيل الاشتراك',
          icon: Icons.error_outline_rounded,
        );
    }
  }

  Future<void> _toggleSubscriber(
    BuildContext context,
    CourseDetailsCubit cubit,
    CourseSubscriberModel subscriber,
  ) async {
    final bool confirmed = await showCourseSubscriberStatusDialog(
      context,
      subscriber: subscriber,
    );

    if (!confirmed || !context.mounted) return;

    final bool blocking = !subscriber.isBlocked;
    final bool updated = await cubit.setSubscriberBlocked(
      subscriber.studentId,
      blocking,
    );

    if (!context.mounted) return;

    if (updated) {
      showAppToast(
        context,
        message: blocking ? 'تم منع اشتراك الطالب' : 'تم تفعيل اشتراك الطالب',
      );
    } else {
      showAppToast(
        context,
        message: cubit.state.courseErrorMessage ?? 'تعذّر تحديث الاشتراك',
        icon: Icons.error_outline_rounded,
      );
    }
  }
}
