import 'package:bta3_physia_admin/core/connection/cubit/network_status_cubit.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:bta3_physia_admin/features/live/data/data_source/firebase_live_sessions_remote_data_source.dart';
import 'package:bta3_physia_admin/features/live/data/data_source/live_sessions_remote_data_source.dart';
import 'package:bta3_physia_admin/features/live/data/repository/live_sessions_repository_impl.dart';
import 'package:bta3_physia_admin/features/live/domain/repository/live_sessions_repository.dart';
import 'package:bta3_physia_admin/features/live/domain/use_case/delete_live_session_use_case.dart';
import 'package:bta3_physia_admin/features/live/domain/use_case/get_live_sessions_use_case.dart';
import 'package:bta3_physia_admin/features/live/domain/use_case/save_live_session_use_case.dart';
import 'package:bta3_physia_admin/features/live/presentation/cubit/live_session_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

void registerLiveDependencies(GetIt getIt) {
  _registerDataSources(getIt);
  _registerRepositories(getIt);
  _registerUseCases(getIt);
  _registerCubits(getIt);
}

void _registerDataSources(GetIt getIt) {
  getIt.registerLazySingleton<LiveSessionsRemoteDataSource>(
    () => FirebaseLiveSessionsRemoteDataSource(
      firebaseFirestore: getIt<FirebaseFirestore>(),
    ),
  );
}

void _registerRepositories(GetIt getIt) {
  getIt.registerLazySingleton<LiveSessionsRepository>(
    () => LiveSessionsRepositoryImpl(
      remoteDataSource: getIt<LiveSessionsRemoteDataSource>(),
    ),
  );
}

void _registerUseCases(GetIt getIt) {
  final LiveSessionsRepository repository = getIt<LiveSessionsRepository>();

  getIt.registerLazySingleton<GetLiveSessionsUseCase>(
    () => GetLiveSessionsUseCase(repository: repository),
  );
  getIt.registerLazySingleton<DeleteLiveSessionUseCase>(
    () => DeleteLiveSessionUseCase(repository: repository),
  );
  getIt.registerLazySingleton<SaveLiveSessionUseCase>(
    () => SaveLiveSessionUseCase(repository: repository),
  );
}

void _registerCubits(GetIt getIt) {
  getIt.registerFactory<LiveSessionCubit>(
    () => LiveSessionCubit(
      getActiveGradesUseCase: getIt<GetActiveGradesUseCase>(),
      getLiveSessionsUseCase: getIt<GetLiveSessionsUseCase>(),
      deleteLiveSessionUseCase: getIt<DeleteLiveSessionUseCase>(),
      saveLiveSessionUseCase: getIt<SaveLiveSessionUseCase>(),
      networkStatusCubit: getIt<NetworkStatusCubit>(),
    ),
  );
}
