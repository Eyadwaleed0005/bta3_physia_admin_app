import 'package:bta3_physia_admin/core/connection/network/network_info.dart';
import 'package:bta3_physia_admin/core/firebase/storage/storage_service.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/data/data_sources/firebase_lesson_quiz_remote_data_source.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/data/data_sources/lesson_quiz_remote_data_source.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/data/repositories/lesson_quiz_repository_impl.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/repositories/lesson_quiz_repository.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/use_case/create_lesson_quiz_question_use_case.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/use_case/delete_lesson_quiz_question_use_case.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/use_case/save_lesson_quiz_answers_use_case.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/use_case/stream_lesson_quiz_use_case.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/use_case/update_lesson_quiz_question_use_case.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/add_lesson_quiz_question_cubit.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/edit_lesson_quiz_question_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

void registerLessonsQuizDependencies(GetIt getIt) {
  _registerDataSources(getIt);
  _registerRepositories(getIt);
  _registerUseCases(getIt);
  _registerCubits(getIt);
}

void _registerDataSources(GetIt getIt) {
  getIt.registerLazySingleton<LessonQuizRemoteDataSource>(
    () => FirebaseLessonQuizRemoteDataSource(
      firebaseFirestore: getIt<FirebaseFirestore>(),
      storageService: getIt<StorageService>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
}

void _registerRepositories(GetIt getIt) {
  getIt.registerLazySingleton<LessonQuizRepository>(
    () => LessonQuizRepositoryImpl(
      remoteDataSource: getIt<LessonQuizRemoteDataSource>(),
    ),
  );
}

void _registerUseCases(GetIt getIt) {
  final LessonQuizRepository repository = getIt<LessonQuizRepository>();

  getIt.registerLazySingleton<StreamLessonQuizUseCase>(
    () => StreamLessonQuizUseCase(repository),
  );
  getIt.registerLazySingleton<CreateLessonQuizQuestionUseCase>(
    () => CreateLessonQuizQuestionUseCase(repository),
  );
  getIt.registerLazySingleton<UpdateLessonQuizQuestionUseCase>(
    () => UpdateLessonQuizQuestionUseCase(repository),
  );
  getIt.registerLazySingleton<DeleteLessonQuizQuestionUseCase>(
    () => DeleteLessonQuizQuestionUseCase(repository),
  );
  getIt.registerLazySingleton<SaveLessonQuizAnswersUseCase>(
    () => SaveLessonQuizAnswersUseCase(repository),
  );
}

void _registerCubits(GetIt getIt) {
  getIt.registerFactory<AddLessonQuizQuestionCubit>(
    () => AddLessonQuizQuestionCubit(
      createLessonQuizQuestionUseCase: getIt<CreateLessonQuizQuestionUseCase>(),
    ),
  );

  getIt.registerFactory<EditLessonQuizQuestionCubit>(
    () => EditLessonQuizQuestionCubit(getIt<UpdateLessonQuizQuestionUseCase>()),
  );
}
