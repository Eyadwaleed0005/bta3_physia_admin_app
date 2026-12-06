import 'package:bta3_physia_admin/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/transition/app_transition.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/args/lesson_quiz_args.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/lesson_quiz_cubit.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/screens/lesson_quiz_question_form_screen.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/screens/lesson_quiz_questions_screen.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/screens/lesson_quiz_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class LessonsQuizRoutes {
  const LessonsQuizRoutes._();

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.lessonQuizSettingsScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! LessonQuizSettingsArgs) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<LessonQuizCubit>(
            create: (_) => getIt<LessonQuizCubit>()
              ..begin(
                exam: arguments.exam,
                courseId: arguments.courseId,
                lessonId: arguments.lessonId,
                lessonTitle: arguments.lessonTitle,
              ),
            child: const LessonQuizSettingsScreen(),
          ),
        );

      case RouteNames.lessonQuizQuestionsScreen:
        // Argument: the shared quiz cubit from the settings screen.
        final Object? arguments = settings.arguments;
        if (arguments is! LessonQuizCubit) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<LessonQuizCubit>.value(
            value: arguments,
            child: const LessonQuizQuestionsScreen(),
          ),
        );

      case RouteNames.lessonQuizQuestionFormScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! LessonQuizQuestionFormArgs) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<LessonQuizCubit>.value(
            value: arguments.cubit,
            child: LessonQuizQuestionFormScreen(
              questionId: arguments.questionId,
            ),
          ),
        );

      default:
        return null;
    }
  }
}
