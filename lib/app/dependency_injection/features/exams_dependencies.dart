import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_manage_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exams_cubit.dart';
import 'package:get_it/get_it.dart';

void registerExamsDependencies(GetIt getIt) {
  getIt.registerFactory<ExamsCubit>(() => ExamsCubit());
  getIt.registerFactory<ExamQuestionsCubit>(() => ExamQuestionsCubit());
  getIt.registerFactory<ExamManageCubit>(() => ExamManageCubit());
}
