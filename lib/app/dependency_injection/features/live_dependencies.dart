import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:bta3_physia_admin/features/live/presentation/cubit/live_cubit.dart';
import 'package:get_it/get_it.dart';

void registerLiveDependencies(GetIt getIt) {
  _registerCubits(getIt);
}

void _registerCubits(GetIt getIt) {
  getIt.registerFactory<LiveCubit>(
    () => LiveCubit(getActiveGradesUseCase: getIt<GetActiveGradesUseCase>()),
  );
}
