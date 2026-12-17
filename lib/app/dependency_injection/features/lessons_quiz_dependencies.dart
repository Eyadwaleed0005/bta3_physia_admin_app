import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/lesson_quiz_cubit.dart';
import 'package:get_it/get_it.dart';

void registerLessonsQuizDependencies(GetIt getIt) {
  getIt.registerFactory<LessonQuizCubit>(() => LessonQuizCubit());
}
