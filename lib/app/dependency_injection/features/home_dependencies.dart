import 'package:bta3_physia_admin/features/courses/domain/use_case/get_course_use_case.dart';
import 'package:bta3_physia_admin/features/home/presentation/cubit/home_cubit.dart';
import 'package:bta3_physia_admin/features/students/domain/use_case/get_students_use_case.dart';
import 'package:get_it/get_it.dart';

void registerHomeDependencies(GetIt getIt) {
  _registerCubits(getIt);
}

void _registerCubits(GetIt getIt) {
  getIt.registerFactory<HomeCubit>(
    () => HomeCubit(
      getCoursesUseCase: getIt<GetCoursesUseCase>(),
      getStudentsUseCase: getIt<GetStudentsUseCase>(),
    ),
  );
}
