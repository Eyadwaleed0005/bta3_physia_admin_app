import 'package:bta3_physia_admin/features/grades/data/data_sources/firebase_grades_remote_data_source.dart';
import 'package:bta3_physia_admin/features/grades/data/data_sources/grades_remote_data_source.dart';
import 'package:bta3_physia_admin/features/grades/data/repositories/grades_repository_impl.dart';
import 'package:bta3_physia_admin/features/grades/domain/repositories/grades_repository.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/add_grade_use_case.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/rename_grade_use_case.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/set_grade_active_use_case.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_grades_use_case.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_inactive_grades_use_case.dart';
import 'package:bta3_physia_admin/features/grades/presentation/cubit/grades_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

void registerGradesDependencies(GetIt getIt) {
  _registerDataSources(getIt);
  _registerRepositories(getIt);
  _registerUseCases(getIt);
  _registerCubits(getIt);
}

void _registerDataSources(GetIt getIt) {
  getIt.registerLazySingleton<GradesRemoteDataSource>(
    () => FirebaseGradesRemoteDataSource(
      firebaseFirestore: getIt<FirebaseFirestore>(),
    ),
  );
}

void _registerRepositories(GetIt getIt) {
  getIt.registerLazySingleton<GradesRepository>(
    () =>
        GradesRepositoryImpl(remoteDataSource: getIt<GradesRemoteDataSource>()),
  );
}

void _registerUseCases(GetIt getIt) {
  getIt.registerLazySingleton<GetGradesUseCase>(
    () => GetGradesUseCase(gradesRepository: getIt<GradesRepository>()),
  );
  getIt.registerLazySingleton<GetActiveGradesUseCase>(
    () => GetActiveGradesUseCase(gradesRepository: getIt<GradesRepository>()),
  );
  getIt.registerLazySingleton<GetInactiveGradesUseCase>(
    () => GetInactiveGradesUseCase(gradesRepository: getIt<GradesRepository>()),
  );
  getIt.registerLazySingleton<AddGradeUseCase>(
    () => AddGradeUseCase(gradesRepository: getIt<GradesRepository>()),
  );
  getIt.registerLazySingleton<RenameGradeUseCase>(
    () => RenameGradeUseCase(gradesRepository: getIt<GradesRepository>()),
  );
  getIt.registerLazySingleton<SetGradeActiveUseCase>(
    () => SetGradeActiveUseCase(gradesRepository: getIt<GradesRepository>()),
  );
}

void _registerCubits(GetIt getIt) {
  getIt.registerFactory<GradesCubit>(
    () => GradesCubit(
      getGradesUseCase: getIt<GetGradesUseCase>(),
      addGradeUseCase: getIt<AddGradeUseCase>(),
      renameGradeUseCase: getIt<RenameGradeUseCase>(),
      setGradeActiveUseCase: getIt<SetGradeActiveUseCase>(),
    ),
  );
}
