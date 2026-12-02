import 'package:bta3_physia_admin/features/lessons/presentation/cubit/lesson_exam_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/lessons_cubit.dart';
import 'package:get_it/get_it.dart';

void registerLessonsDependencies(GetIt getIt) {
  getIt.registerFactory<LessonsCubit>(() => LessonsCubit());
  getIt.registerFactory<LessonExamCubit>(() => LessonExamCubit());
}
