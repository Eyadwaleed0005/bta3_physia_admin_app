import 'package:bta3_physia_admin/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/transition/app_transition.dart';
import 'package:bta3_physia_admin/features/exams/domain/entities/exam_draft_entity.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/create_exam_question_use_case.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/create_exam_use_case.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/delete_exam_question_use_case.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/delete_exam_use_case.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/get_exam_by_id_use_case.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/update_exam_question_use_case.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/update_exam_use_case.dart';
import 'package:bta3_physia_admin/features/exams/presentation/args/exam_args.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/add_exam_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/edit_exam_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_results_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/view_exams_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/screens/exam_edit_screen.dart';
import 'package:bta3_physia_admin/features/exams/presentation/screens/exam_result_attempt_details_screen.dart';
import 'package:bta3_physia_admin/features/exams/presentation/screens/exam_result_attempts_screen.dart';
import 'package:bta3_physia_admin/features/exams/presentation/screens/exam_create_screen.dart';
import 'package:bta3_physia_admin/features/exams/presentation/screens/exam_manage_screen.dart';
import 'package:bta3_physia_admin/features/exams/presentation/screens/exam_question_form_screen.dart';
import 'package:bta3_physia_admin/features/exams/presentation/screens/exam_questions_screen.dart';
import 'package:bta3_physia_admin/features/exams/presentation/screens/exam_view_screen.dart';
import 'package:bta3_physia_admin/features/grades/domain/repositories/grades_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class ExamsRoutes {
  const ExamsRoutes._();

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.examScreen:
        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<ViewExamsCubit>(
            create: (context) => getIt<ViewExamsCubit>()..loadData(),
            child: const ExamViewScreen(),
          ),
        );

      case RouteNames.examCreateScreen:
        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<AddExamCubit>(
            create: (context) => getIt<AddExamCubit>()..loadGrades(),
            child: const ExamCreateScreen(),
          ),
        );

      case RouteNames.examEditScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! ExamSettingsArgs) return null;

        final String examId = arguments.examId;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<EditExamCubit>(
            create: (context) => _createEditExamCubit(examId)..initialize(),
            child: const ExamEditScreen(),
          ),
        );

      case RouteNames.examQuestionsScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! ExamQuestionsArgs) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<ExamQuestionsCubit>(
            create: (context) {
              return _createQuestionsCubit(
                examId: arguments.examId,
                examDraft: arguments.examDraft,
              )..initialize();
            },
            child: const ExamQuestionsScreen(),
          ),
        );

      case RouteNames.examQuestionFormScreen:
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
        final Object? arguments = settings.arguments;
        if (arguments is! String) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<EditExamCubit>(
            create: (context) => _createEditExamCubit(arguments)..initialize(),
            child: const ExamManageScreen(),
          ),
        );

      case RouteNames.examAttemptsScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! String) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<ExamResultsCubit>(
            create: (context) =>
                getIt<ExamResultsCubit>()..loadExamResults(examId: arguments),
            child: const ExamResultAttemptsScreen(),
          ),
        );

      case RouteNames.examAttemptDetailsScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! ExamAttemptDetailsArgs) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<ExamResultsCubit>.value(
            value: arguments.cubit,
            child: ExamResultAttemptDetailsScreen(
              attemptId: arguments.attemptId,
            ),
          ),
        );

      default:
        return null;
    }
  }

  static EditExamCubit _createEditExamCubit(String examId) {
    return EditExamCubit(
      examId: examId,
      getExamByIdUseCase: getIt<GetExamByIdUseCase>(),
      updateExamUseCase: getIt<UpdateExamUseCase>(),
      deleteExamUseCase: getIt<DeleteExamUseCase>(),
      gradesRepository: getIt<GradesRepository>(),
    );
  }

  static ExamQuestionsCubit _createQuestionsCubit({
    String? examId,
    ExamDraftEntity? examDraft,
  }) {
    return ExamQuestionsCubit(
      getExamByIdUseCase: getIt<GetExamByIdUseCase>(),
      createExamUseCase: getIt<CreateExamUseCase>(),
      createExamQuestionUseCase: getIt<CreateExamQuestionUseCase>(),
      updateExamQuestionUseCase: getIt<UpdateExamQuestionUseCase>(),
      deleteExamQuestionUseCase: getIt<DeleteExamQuestionUseCase>(),
      examId: examId,
      examDraft: examDraft,
    );
  }
}
