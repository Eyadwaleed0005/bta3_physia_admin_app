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
  final GradesRepository repository = getIt<GradesRepository>();

  getIt.registerLazySingleton<GetGradesUseCase>(
    () => GetGradesUseCase(gradesRepository: repository),
  );
  getIt.registerLazySingleton<GetActiveGradesUseCase>(
    () => GetActiveGradesUseCase(gradesRepository: repository),
  );
  getIt.registerLazySingleton<GetInactiveGradesUseCase>(
    () => GetInactiveGradesUseCase(gradesRepository: repository),
  );
  getIt.registerLazySingleton<AddGradeUseCase>(
    () => AddGradeUseCase(gradesRepository: repository),
  );
  getIt.registerLazySingleton<RenameGradeUseCase>(
    () => RenameGradeUseCase(gradesRepository: repository),
  );
  getIt.registerLazySingleton<SetGradeActiveUseCase>(
    () => SetGradeActiveUseCase(gradesRepository: repository),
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
