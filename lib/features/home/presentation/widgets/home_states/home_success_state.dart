import 'package:bta3_physia_admin/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia_admin/features/home/data/models/dashboard_overview_model.dart';
import 'package:bta3_physia_admin/features/home/presentation/cubit/home_cubit.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_screen_content_widgets/course_subscription_section.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_screen_content_widgets/student_total_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeSuccessState extends StatelessWidget {
  const HomeSuccessState({super.key, required this.overview});

  final DashboardOverviewModel overview;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        StudentTotalCard(overview: overview),
        verticalSpace(22),
        CourseSubscriptionSection(
          overview: overview,
          onViewCourse: (CourseSubscription subscription) =>
              _openCourse(context, subscription),
        ),
      ],
    );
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
