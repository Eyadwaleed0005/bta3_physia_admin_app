import 'package:bta3_physia_admin/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/transition/app_transition.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/add_course_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_subscription_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/edit_course_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/screens/add_course_screen.dart';
import 'package:bta3_physia_admin/features/courses/presentation/screens/edit_course_screen.dart';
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
          screen: BlocProvider<CourseCubit>(
            create: (context) => getIt<CourseCubit>()..load(),
            child: const CoursesScreen(),
          ),
        );

      case RouteNames.courseCreateScreen:
        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<AddCourseCubit>(
            create: (context) => getIt<AddCourseCubit>()..load(),
            child: const AddCourseScreen(),
          ),
        );

      case RouteNames.courseDetailsScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! String) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<CourseDetailsCubit>(
            create: (context) => getIt<CourseDetailsCubit>()..load(arguments),
            child: const CourseDetailsScreen(),
          ),
        );

      case RouteNames.courseSettingsScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! String) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<EditCourseCubit>(
            create: (context) =>
                getIt<EditCourseCubit>()..initialize(arguments),
            child: const CourseSettingsScreen(),
          ),
        );

      case RouteNames.courseEditScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! EditCourseCubit) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<EditCourseCubit>.value(
            value: arguments,
            child: const EditCourseScreen(),
          ),
        );

      case RouteNames.courseSubscribersScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! String) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<CourseSubscriptionCubit>(
            create: (context) =>
                getIt<CourseSubscriptionCubit>()..load(arguments),
            child: const CourseSubscribersScreen(),
          ),
        );

      default:
        return null;
    }
  }
}
