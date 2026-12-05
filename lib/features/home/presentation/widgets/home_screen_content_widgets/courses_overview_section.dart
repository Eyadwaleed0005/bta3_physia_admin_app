import 'package:bta3_physia_admin/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/widgets/app_shimmer.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia_admin/features/home/data/models/courses_overview_model.dart';
import 'package:bta3_physia_admin/features/home/presentation/cubit/home_cubit.dart';
import 'package:bta3_physia_admin/features/home/presentation/cubit/home_state.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_screen_content_widgets/course_subscription_section.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_states/home_section_failure_state.dart';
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
        return const _CoursesLoadingState();

      case HomeSectionStatus.empty:
      case HomeSectionStatus.success:
        return CourseSubscriptionSection(
          courses: courses,
          onViewCourse: (CourseSubscription subscription) =>
              _openCourse(context, subscription),
        );

      case HomeSectionStatus.failure:
        return HomeSectionFailureState(
          title: 'تعذّر تحميل اشتراكات الكورسات',
          message:
              errorMessage ??
              'حصل خطأ أثناء تحميل اشتراكات الكورسات. حاول مرة أخرى.',
          onRetry: onRetry,
        );
    }
  }

  Future<void> _openCourse(
    BuildContext context,
    CourseSubscription subscription,
  ) async {
    final String? courseId = subscription.courseId;

    if (courseId == null) return;

    final CourseDetailsCubit detailsCubit = getIt<CourseDetailsCubit>()
      ..load(courseId);

    await Navigator.of(context)
        .pushNamed(RouteNames.courseDetailsScreen, arguments: detailsCubit);

    await detailsCubit.close();

    if (!context.mounted) return;

    // Course subscriptions may have changed while the details were open.
    await context.read<HomeCubit>().refresh();
  }
}

class _CoursesLoadingState extends StatelessWidget {
  const _CoursesLoadingState();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppSkeletonBox(width: 170, height: 18, radius: 12),
          ),
          verticalSpace(14),
          const AppSkeletonBox(height: 132, radius: 24),
          verticalSpace(14),
          const AppSkeletonBox(height: 132, radius: 24),
        ],
      ),
    );
  }
}
