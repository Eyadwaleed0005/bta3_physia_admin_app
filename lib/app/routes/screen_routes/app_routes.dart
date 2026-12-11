import 'package:bta3_physia_admin/app/routes/screen_routes/feature/app_startup_routes.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/feature/courses_routes.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/feature/exams_routes.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/feature/grades_routes.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/feature/home_routes.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/feature/lessons_quiz_routes.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/feature/lessons_routes.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/feature/live_routes.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/feature/main_navigation.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/feature/students_routes.dart';
import 'package:flutter/material.dart';

abstract final class AppRoutes {
  const AppRoutes._();

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    return AppStartupRoutes.generateRoute(settings) ??
        MainNavigationRoutes.generateRoute(settings) ??
        HomeRoutes.generateRoute(settings) ??
        StudentsRoutes.generateRoute(settings) ??
        GradesRoutes.generateRoute(settings) ??
        LiveRoutes.generateRoute(settings) ??
        CoursesRoutes.generateRoute(settings) ??
        LessonsRoutes.generateRoute(settings) ??
        LessonsQuizRoutes.generateRoute(settings) ??
        ExamsRoutes.generateRoute(settings) ??
        _buildUnknownRoute(settings);
  }

  static Route<dynamic> _buildUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) {
        return const Scaffold(
          body: Center(
            child: Text(
              'الصفحة المطلوبة غير موجودة',
              textDirection: TextDirection.rtl,
            ),
          ),
        );
      },
    );
  }
}
