import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/courses_cubit.dart';
import 'package:get_it/get_it.dart';

void registerCoursesDependencies(GetIt getIt) {
  getIt.registerFactory<CoursesCubit>(() => CoursesCubit());
  getIt.registerFactory<CourseDetailsCubit>(() => CourseDetailsCubit());
}
