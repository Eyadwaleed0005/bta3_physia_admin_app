import 'package:bta3_physia_admin/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/transition/app_transition.dart';
import 'package:bta3_physia_admin/features/lessons/domain/use_case/create_lesson_use_case.dart';
import 'package:bta3_physia_admin/features/lessons/domain/use_case/delete_lesson_use_case.dart';
import 'package:bta3_physia_admin/features/lessons/domain/use_case/get_lesson_by_id_use_case.dart';
import 'package:bta3_physia_admin/features/lessons/domain/use_case/update_lesson_use_case.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/args/lesson_args.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/add_lesson_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/add_lesson_pdf_picker_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/edit_lesson_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/view_lessons_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/screens/add_lesson_screen.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/screens/edit_lesson_screen.dart';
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
          screen: BlocProvider<ViewLessonsCubit>(
            create: (_) =>
                getIt<ViewLessonsCubit>()
                  ..initialize(courseId: arguments.courseId),
            child: LessonsScreen(args: arguments),
          ),
        );

      case RouteNames.lessonCreateScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! LessonDataScreenArgs) return null;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: MultiBlocProvider(
            providers: [
              BlocProvider<AddLessonCubit>(
                create: (_) =>
                    _createAddLessonCubit(arguments.courseId)..load(),
              ),
              BlocProvider<AddLessonPdfPickerCubit>(
                create: (_) => getIt<AddLessonPdfPickerCubit>(),
              ),
            ],
            child: AddLessonScreen(args: arguments),
          ),
        );

      case RouteNames.lessonEditScreen:
        final Object? arguments = settings.arguments;
        if (arguments is! LessonDataScreenArgs) return null;

        final String? lessonId = arguments.lessonId;
        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<EditLessonCubit>(
            create: (_) => _createEditLessonCubit(lessonId!)..initialize(),
            child: EditLessonScreen(args: arguments),
          ),
        );

      default:
        return null;
    }
  }

  static AddLessonCubit _createAddLessonCubit(String courseId) {
    return AddLessonCubit(
      courseId: courseId,
      createLessonUseCase: getIt<CreateLessonUseCase>(),
    );
  }

  static EditLessonCubit _createEditLessonCubit(String lessonId) {
    return EditLessonCubit(
      lessonId: lessonId,
      getLessonByIdUseCase: getIt<GetLessonByIdUseCase>(),
      updateLessonUseCase: getIt<UpdateLessonUseCase>(),
      deleteLessonUseCase: getIt<DeleteLessonUseCase>(),
    );
  }
}
