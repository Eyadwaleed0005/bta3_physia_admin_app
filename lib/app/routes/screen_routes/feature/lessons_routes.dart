import 'package:bta3_physia_admin/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/transition/app_transition.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/args/lesson_args.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/lesson_exam_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/lessons_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/screens/lesson_data_screen.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/screens/lesson_exam_settings_screen.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/screens/lesson_question_form_screen.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/screens/lesson_questions_screen.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/screens/lessons_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class LessonsRoutes {
  const LessonsRoutes._();

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.lessonsScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! LessonsScreenArgs) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<LessonsCubit>(
            create: (_) => getIt<LessonsCubit>()
              ..load(arguments.courseId, courseTitle: arguments.courseTitle),
            child: const LessonsScreen(),
          ),
        );

      case RouteNames.lessonDataScreen:
        // Argument: the shared lessons cubit from the lessons list.
        final Object? arguments = settings.arguments;
        if (arguments is! LessonsCubit) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<LessonsCubit>.value(
            value: arguments,
            child: const LessonDataScreen(),
          ),
        );

      case RouteNames.lessonExamSettingsScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! LessonExamSettingsArgs) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<LessonExamCubit>(
            create: (_) => getIt<LessonExamCubit>()
              ..begin(
                exam: arguments.exam,
                courseId: arguments.courseId,
                lessonId: arguments.lessonId,
                lessonTitle: arguments.lessonTitle,
              ),
            child: const LessonExamSettingsScreen(),
          ),
        );

      case RouteNames.lessonQuestionsScreen:
        // Argument: the shared exam cubit from the exam settings screen.
        final Object? arguments = settings.arguments;
        if (arguments is! LessonExamCubit) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<LessonExamCubit>.value(
            value: arguments,
            child: const LessonQuestionsScreen(),
          ),
        );

      case RouteNames.lessonQuestionFormScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! LessonQuestionFormArgs) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<LessonExamCubit>.value(
            value: arguments.cubit,
            child: LessonQuestionFormScreen(questionId: arguments.questionId),
          ),
        );

      default:
        return null;
    }
  }
}
