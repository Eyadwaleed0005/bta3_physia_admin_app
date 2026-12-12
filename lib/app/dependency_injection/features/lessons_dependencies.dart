import 'package:bta3_physia_admin/core/connection/network/network_info.dart';
import 'package:bta3_physia_admin/core/firebase/storage/storage_service.dart';
import 'package:bta3_physia_admin/features/lessons/data/data_sources/firebase_lessons_remote_data_source.dart';
import 'package:bta3_physia_admin/features/lessons/data/data_sources/lessons_remote_data_source.dart';
import 'package:bta3_physia_admin/features/lessons/data/repositories/lessons_repository_impl.dart';
import 'package:bta3_physia_admin/features/lessons/domain/repositories/lessons_repository.dart';
import 'package:bta3_physia_admin/features/lessons/domain/use_case/create_lesson_use_case.dart';
import 'package:bta3_physia_admin/features/lessons/domain/use_case/delete_lesson_use_case.dart';
import 'package:bta3_physia_admin/features/lessons/domain/use_case/get_lesson_by_id_use_case.dart';
import 'package:bta3_physia_admin/features/lessons/domain/use_case/get_lessons_use_case.dart';
import 'package:bta3_physia_admin/features/lessons/domain/use_case/stream_lessons_use_case.dart';
import 'package:bta3_physia_admin/features/lessons/domain/use_case/update_lesson_use_case.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/add_lesson_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/add_lesson_pdf_picker_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/view_lessons_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

void registerLessonsDependencies(GetIt getIt) {
  _registerDataSources(getIt);
  _registerRepositories(getIt);
  _registerUseCases(getIt);
  _registerCubits(getIt);
}

void _registerDataSources(GetIt getIt) {
  getIt.registerLazySingleton<LessonsRemoteDataSource>(
    () => FirebaseLessonsRemoteDataSource(
      firebaseFirestore: getIt<FirebaseFirestore>(),
      storageService: getIt<StorageService>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
}

void _registerRepositories(GetIt getIt) {
  getIt.registerLazySingleton<LessonsRepository>(
    () => LessonsRepositoryImpl(
      remoteDataSource: getIt<LessonsRemoteDataSource>(),
    ),
  );
}

void _registerUseCases(GetIt getIt) {
  final LessonsRepository repository = getIt<LessonsRepository>();

  getIt.registerLazySingleton<GetLessonsUseCase>(
    () => GetLessonsUseCase(repository: repository),
  );
  getIt.registerLazySingleton<StreamLessonsUseCase>(
    () => StreamLessonsUseCase(repository: repository),
  );
  getIt.registerLazySingleton<GetLessonByIdUseCase>(
    () => GetLessonByIdUseCase(repository: repository),
  );
  getIt.registerLazySingleton<CreateLessonUseCase>(
    () => CreateLessonUseCase(repository: repository),
  );
  getIt.registerLazySingleton<UpdateLessonUseCase>(
    () => UpdateLessonUseCase(repository: repository),
  );
  getIt.registerLazySingleton<DeleteLessonUseCase>(
    () => DeleteLessonUseCase(repository: repository),
  );
}

void _registerCubits(GetIt getIt) {
  getIt.registerFactory<ViewLessonsCubit>(
    () => ViewLessonsCubit(streamLessonsUseCase: getIt<StreamLessonsUseCase>()),
  );

  getIt.registerFactory<AddLessonCubit>(
    () => AddLessonCubit(createLessonUseCase: getIt<CreateLessonUseCase>()),
  );

  getIt.registerFactory<AddLessonPdfPickerCubit>(
    () => AddLessonPdfPickerCubit(),
  );
}
