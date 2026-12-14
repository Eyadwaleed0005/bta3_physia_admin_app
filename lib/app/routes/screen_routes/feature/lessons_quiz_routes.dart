import 'package:bta3_physia_admin/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/transition/app_transition.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/use_case/delete_lesson_quiz_question_use_case.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/use_case/save_lesson_quiz_answers_use_case.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/use_case/stream_lesson_quiz_use_case.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/args/lesson_quiz_args.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/add_lesson_quiz_question_cubit.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/edit_lesson_quiz_question_cubit.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/lesson_quiz_cubit.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/screens/add_lesson_quiz_question_screen.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/screens/edit_lesson_quiz_question_screen.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/screens/lesson_quiz_questions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class LessonsQuizRoutes {
  const LessonsQuizRoutes._();

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.lessonQuizQuestionsScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! LessonQuizQuestionsArgs) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<LessonQuizCubit>(
            create: (_) =>
                _createLessonQuizCubit(arguments.lessonId)..initialize(),
            child: const LessonQuizQuestionsScreen(),
          ),
        );

      case RouteNames.lessonQuizQuestionCreateScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! LessonQuizQuestionCreateArgs) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<AddLessonQuizQuestionCubit>(
            create: (_) => getIt<AddLessonQuizQuestionCubit>(),
            child: AddLessonQuizQuestionScreen(args: arguments),
          ),
        );

      case RouteNames.lessonQuizQuestionEditScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! LessonQuizQuestionEditArgs) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<EditLessonQuizQuestionCubit>(
            create: (_) => getIt<EditLessonQuizQuestionCubit>(),
            child: EditLessonQuizQuestionScreen(args: arguments),
          ),
        );

      default:
        return null;
    }
  }

  static LessonQuizCubit _createLessonQuizCubit(String lessonId) {
    return LessonQuizCubit(
      lessonId: lessonId,
      streamLessonQuizUseCase: getIt<StreamLessonQuizUseCase>(),
      deleteLessonQuizQuestionUseCase: getIt<DeleteLessonQuizQuestionUseCase>(),
      saveLessonQuizAnswersUseCase: getIt<SaveLessonQuizAnswersUseCase>(),
    );
  }
}