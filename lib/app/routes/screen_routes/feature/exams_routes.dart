import 'package:bta3_physia_admin/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/transition/app_transition.dart';
import 'package:bta3_physia_admin/features/exams/presentation/args/exam_args.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_manage_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exams_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/screens/exam_attempt_details_screen.dart';
import 'package:bta3_physia_admin/features/exams/presentation/screens/exam_attempts_screen.dart';
import 'package:bta3_physia_admin/features/exams/presentation/screens/exam_manage_screen.dart';
import 'package:bta3_physia_admin/features/exams/presentation/screens/exam_question_form_screen.dart';
import 'package:bta3_physia_admin/features/exams/presentation/screens/exam_questions_screen.dart';
import 'package:bta3_physia_admin/features/exams/presentation/screens/exam_create_screen.dart';
import 'package:bta3_physia_admin/features/exams/presentation/screens/exams_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class ExamsRoutes {
  const ExamsRoutes._();

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.examScreen:
        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<ExamsCubit>(
            create: (context) => getIt<ExamsCubit>()..load(),
            child: const ExamsScreen(),
          ),
        );

      case RouteNames.examCreateScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! ExamSettingsArgs) return null;

        final String? examId = arguments.examId;
        final bool comeFromManage = arguments.comeFromManage ?? false;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<ExamQuestionsCubit>(
            create: (_) {
              final ExamQuestionsCubit cubit = getIt<ExamQuestionsCubit>();

              if (examId == null) {
                cubit.beginCreate();
              } else {
                cubit.beginEdit(examId);
              }

              return cubit;
            },
            child: ExamCreateScreen(comeFromManage: comeFromManage),
          ),
        );

      case RouteNames.examQuestionsScreen:
        // Argument: the shared questions cubit from the create/edit screen.
        final Object? arguments = settings.arguments;
        if (arguments is! ExamQuestionsCubit) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<ExamQuestionsCubit>.value(
            value: arguments,
            child: const ExamQuestionsScreen(),
          ),
        );

      case RouteNames.examQuestionFormScreen:
        // Argument: the shared questions cubit + optional question id.
        final Object? arguments = settings.arguments;
        if (arguments is! ExamQuestionFormArgs) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<ExamQuestionsCubit>.value(
            value: arguments.cubit,
            child: ExamQuestionFormScreen(questionId: arguments.questionId),
          ),
        );

      case RouteNames.examManageScreen:
        // Argument: the exam id.
        final Object? arguments = settings.arguments;
        if (arguments is! String) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<ExamManageCubit>(
            create: (_) => getIt<ExamManageCubit>()..load(arguments),
            child: const ExamManageScreen(),
          ),
        );

      case RouteNames.examAttemptsScreen:
        // Argument: the shared exam cubit from the manage screen.
        final Object? arguments = settings.arguments;
        if (arguments is! ExamManageCubit) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<ExamManageCubit>.value(
            value: arguments,
            child: const ExamAttemptsScreen(),
          ),
        );

      case RouteNames.examAttemptDetailsScreen:
        // Argument: the shared exam cubit + the attempt id.
        final Object? arguments = settings.arguments;
        if (arguments is! ExamAttemptDetailsArgs) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<ExamManageCubit>.value(
            value: arguments.cubit,
            child: ExamAttemptDetailsScreen(attemptId: arguments.attemptId),
          ),
        );

      default:
        return null;
    }
  }
}
