import 'package:bta3_physia_admin/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/transition/app_transition.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/courses_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/screens/course_data_screen.dart';
import 'package:bta3_physia_admin/features/courses/presentation/screens/course_details_screen.dart';
import 'package:bta3_physia_admin/features/courses/presentation/screens/course_settings_screen.dart';
import 'package:bta3_physia_admin/features/courses/presentation/screens/course_subscribers_screen.dart';
import 'package:bta3_physia_admin/features/courses/presentation/screens/courses_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class CoursesRoutes {
  const CoursesRoutes._();

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.courseScreen:
        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<CoursesCubit>(
            create: (context) => getIt<CoursesCubit>()..load(),
            child: const CoursesScreen(),
          ),
        );

      case RouteNames.courseDetailsScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! CourseDetailsCubit) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<CourseDetailsCubit>.value(
            value: arguments,
            child: CourseDetailsScreen(),
          ),
        );

      case RouteNames.courseSettingsScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! CourseDetailsCubit) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<CourseDetailsCubit>.value(
            value: arguments,
            child: CourseSettingsScreen(),
          ),
        );

      case RouteNames.courseDataScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! CourseDetailsCubit) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<CourseDetailsCubit>.value(
            value: arguments,
            child: CourseDataScreen(),
          ),
        );

      case RouteNames.courseSubscribersScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! CourseDetailsCubit) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<CourseDetailsCubit>.value(
            value: arguments,
            child: CourseSubscribersScreen(),
          ),
        );

      default:
        return null;
    }
  }
}
