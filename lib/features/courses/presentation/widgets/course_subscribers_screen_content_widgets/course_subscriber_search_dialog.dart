import 'dart:async';

import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_search_bar.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_subscription_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_subscription_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_subscribers_screen_content_widgets/course_subscribers_states/course_subscribers_search_failure_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_subscribers_screen_content_widgets/course_subscribers_states/course_subscribers_search_idle_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_subscribers_screen_content_widgets/course_subscribers_states/course_subscribers_search_loading_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_subscribers_screen_content_widgets/course_subscribers_states/course_subscribers_search_no_results_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_subscribers_screen_content_widgets/course_subscribers_states/course_subscribers_search_no_students_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_subscribers_screen_content_widgets/course_subscribers_states/course_subscribers_search_results_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_dialogs/course_dialogs.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CourseSubscriberSearchBody extends StatefulWidget {
  const CourseSubscriberSearchBody({super.key});

  @override
  State<CourseSubscriberSearchBody> createState() =>
      _CourseSubscriberSearchBodyState();
}

class _CourseSubscriberSearchBodyState
    extends State<CourseSubscriberSearchBody> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseSubscriptionCubit, CourseSubscriptionState>(
      builder: (BuildContext context, CourseSubscriptionState state) {
        final CourseSubscriptionCubit cubit = context
            .read<CourseSubscriptionCubit>();
        final CourseEntity? course = state.course;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'تفعيل كورس لطالب',
              textAlign: TextAlign.center,
              style: AppTextStyle.font16TextLightBoldTajawal(),
            ),
            verticalSpace(4),
            Text(
              course?.name ?? 'الكورس',
              textAlign: TextAlign.center,
              style: AppTextStyle.font13TextHighLightBoldTajawal(),
            ),
            verticalSpace(14),
            CustomSearchBar(
              controller: _controller,
              hintText: 'nour@example.com',
              onChanged: cubit.updateSearchQuery,
            ),
            verticalSpace(14),
            _buildResults(context, cubit, state),
          ],
        );
      },
    );
  }

  Widget _buildResults(
    BuildContext context,
    CourseSubscriptionCubit cubit,
    CourseSubscriptionState state,
  ) {
    switch (state.searchStatus) {
      case CourseSearchStatus.loading:
        return const CourseSubscribersSearchLoadingState();

      case CourseSearchStatus.idle:
        return const CourseSubscribersSearchIdleState();

      case CourseSearchStatus.failure:
        return CourseSubscribersSearchFailureState(
          message: state.studentsErrorMessage ?? 'أعد المحاولة.',
          onRetry: cubit.loadStudentsForSearch,
        );

      case CourseSearchStatus.noStudents:
        return const CourseSubscribersSearchNoStudentsState();

      case CourseSearchStatus.noResults:
        return const CourseSubscribersSearchNoResultsState();

      case CourseSearchStatus.results:
        return CourseSubscribersSearchResultsState(
          results: state.searchResults,
          labelOf: cubit.enrollmentLabel,
          gradeLabelOf: state.gradeLabelOf,
          isSubscribed: cubit.isStudentEnrolled,
          canSubscribe: cubit.canStudentEnrolled,
          onStudentTap: (StudentEntity student) =>
              _enrollStudent(cubit, student),
        );
    }
  }

  Future<void> _enrollStudent(
    CourseSubscriptionCubit cubit,
    StudentEntity student,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();

    final CourseEntity? course = cubit.state.course;
    final CourseEnrollmentOutcome? blocker = cubit.validateEnrollment(student);

    if (blocker != null) {
      switch (blocker) {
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
        case CourseEnrollmentOutcome.enrolled:
          break;
      }
      return;
    }

    final bool confirmed = await showCourseEnrollmentConfirmDialog(
      context,
      studentName: student.name,
      studentEmail: student.email,
      courseTitle: course?.name ?? 'الكورس',
      gradeLabel: cubit.state.gradeLabel,
    );

    if (!confirmed || !mounted) return;

    // The subscribers screen performs the enrollment after both dialogs close,
    // so the search dialog does not stay open behind the confirmation.
    Navigator.of(context).pop(student);
  }
}
