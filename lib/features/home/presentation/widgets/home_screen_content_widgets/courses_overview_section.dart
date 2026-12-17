import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/features/home/data/models/courses_overview_model.dart';
import 'package:bta3_physia_admin/features/home/presentation/cubit/home_cubit.dart';
import 'package:bta3_physia_admin/features/home/presentation/cubit/home_state.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_screen_content_widgets/course_subscription_section.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_states/home_courses_loading_state.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_states/home_failure_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CoursesOverviewSection extends StatelessWidget {
  const CoursesOverviewSection({
    super.key,
    required this.status,
    required this.onRetry,
    this.courses,
    this.errorMessage,
  });

  final HomeSectionStatus status;
  final CoursesOverviewModel? courses;
  final String? errorMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case HomeSectionStatus.loading:
        return const HomeCoursesLoadingState();

      case HomeSectionStatus.failure:
        return HomeFailureState(
          title: 'تعذّر تحميل اشتراكات الكورسات',
          message:
              errorMessage ??
              'حصل خطأ أثناء تحميل اشتراكات الكورسات. حاول مرة أخرى.',
          onRetry: onRetry,
        );

      case HomeSectionStatus.empty:
      case HomeSectionStatus.success:
        return CourseSubscriptionSection(
          courses: courses,
          onViewCourse: (CourseSubscription subscription) =>
              _openCourse(context, subscription),
        );
    }
  }

  Future<void> _openCourse(
    BuildContext context,
    CourseSubscription subscription,
  ) async {
    final String? courseId = subscription.courseId;

    if (courseId == null) return;

    await Navigator.of(context)
        .pushNamed(RouteNames.courseDetailsScreen, arguments: courseId);

    if (!context.mounted) return;

    await context.read<HomeCubit>().refresh();
  }
}
