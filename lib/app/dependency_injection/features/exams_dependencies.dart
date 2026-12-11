import 'package:bta3_physia_admin/core/firebase/storage/storage_service.dart';
import 'package:bta3_physia_admin/features/exams/data/data_sources/exams_remote_data_source.dart';
import 'package:bta3_physia_admin/features/exams/data/data_sources/firebase_exams_remote_data_source.dart';
import 'package:bta3_physia_admin/features/exams/data/repositories/exams_remote_data_source_impl.dart';
import 'package:bta3_physia_admin/features/exams/data/services/exam_creation_service.dart';
import 'package:bta3_physia_admin/features/exams/data/services/exam_deletion_service.dart';
import 'package:bta3_physia_admin/features/exams/data/services/exam_firestore_guard_service.dart';
import 'package:bta3_physia_admin/features/exams/data/services/exam_query_service.dart';
import 'package:bta3_physia_admin/features/exams/data/services/exam_question_image_service.dart';
import 'package:bta3_physia_admin/features/exams/data/services/exam_results_query_service.dart';
import 'package:bta3_physia_admin/features/exams/data/services/exam_update_service.dart';
import 'package:bta3_physia_admin/features/exams/data/validation/exams_data_validator.dart';
import 'package:bta3_physia_admin/features/exams/data/validation/policy/exam_editing_policy.dart';
import 'package:bta3_physia_admin/features/exams/domain/repositories/exams_repository.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/create_exam_question_use_case.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/create_exam_use_case.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/delete_exam_question_use_case.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/delete_exam_use_case.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/get_exam_by_id_use_case.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/get_exam_results_use_case.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/get_exams_use_case.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/stream_exam_results_use_case.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/stream_exams_use_case.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/update_exam_question_use_case.dart';
import 'package:bta3_physia_admin/features/exams/domain/use_case/update_exam_use_case.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/add_exam_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_results_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/view_exams_cubit.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

void registerExamsDependencies(GetIt getIt) {
  _registerValidators(getIt);
  _registerServices(getIt);
  _registerDataSources(getIt);
  _registerRepositories(getIt);
  _registerUseCases(getIt);
  _registerCubits(getIt);
}

void _registerValidators(GetIt getIt) {
  getIt.registerLazySingleton<ExamsDataValidator>(
    () => const ExamsDataValidator(),
  );

  getIt.registerLazySingleton<ExamEditingPolicy>(
    () => const ExamEditingPolicy(),
  );
}

void _registerServices(GetIt getIt) {
  getIt.registerLazySingleton<ExamFirestoreGuardService>(
    () => ExamFirestoreGuardService(
      examEditingPolicy: getIt<ExamEditingPolicy>(),
    ),
  );

  getIt.registerLazySingleton<ExamQuestionImageService>(
    () => ExamQuestionImageService(
      storageService: getIt<StorageService>(),
      firebaseFirestore: getIt<FirebaseFirestore>(),
    ),
  );

  getIt.registerLazySingleton<ExamQueryService>(
    () => ExamQueryService(
      firebaseFirestore: getIt<FirebaseFirestore>(),
      examsDataValidator: getIt<ExamsDataValidator>(),
      examFirestoreGuardService: getIt<ExamFirestoreGuardService>(),
    ),
  );

  getIt.registerLazySingleton<ExamResultsQueryService>(
    () => ExamResultsQueryService(
      firebaseFirestore: getIt<FirebaseFirestore>(),
      examsDataValidator: getIt<ExamsDataValidator>(),
      examFirestoreGuardService: getIt<ExamFirestoreGuardService>(),
    ),
  );

  getIt.registerLazySingleton<ExamCreationService>(
    () => ExamCreationService(
      firebaseFirestore: getIt<FirebaseFirestore>(),
      examsDataValidator: getIt<ExamsDataValidator>(),
      examFirestoreGuardService: getIt<ExamFirestoreGuardService>(),
      examQuestionImageService: getIt<ExamQuestionImageService>(),
    ),
  );

  getIt.registerLazySingleton<ExamUpdateService>(
    () => ExamUpdateService(
      firebaseFirestore: getIt<FirebaseFirestore>(),
      examsDataValidator: getIt<ExamsDataValidator>(),
      examFirestoreGuardService: getIt<ExamFirestoreGuardService>(),
      examQuestionImageService: getIt<ExamQuestionImageService>(),
    ),
  );

  getIt.registerLazySingleton<ExamDeletionService>(
    () => ExamDeletionService(
      firebaseFirestore: getIt<FirebaseFirestore>(),
      examsDataValidator: getIt<ExamsDataValidator>(),
      examEditingPolicy: getIt<ExamEditingPolicy>(),
      examQuestionImageService: getIt<ExamQuestionImageService>(),
    ),
  );
}

void _registerDataSources(GetIt getIt) {
  getIt.registerLazySingleton<ExamsRemoteDataSource>(
    () => FirebaseExamsRemoteDataSource(
      examQueryService: getIt<ExamQueryService>(),
      examResultsQueryService: getIt<ExamResultsQueryService>(),
      examCreationService: getIt<ExamCreationService>(),
      examUpdateService: getIt<ExamUpdateService>(),
      examDeletionService: getIt<ExamDeletionService>(),
    ),
  );
}

void _registerRepositories(GetIt getIt) {
  getIt.registerLazySingleton<ExamsRepository>(
    () => ExamsRepositoryImpl(remoteDataSource: getIt<ExamsRemoteDataSource>()),
  );
}

void _registerUseCases(GetIt getIt) {
  final ExamsRepository repository = getIt<ExamsRepository>();

  getIt.registerLazySingleton<GetExamsUseCase>(
    () => GetExamsUseCase(repository),
  );
  getIt.registerLazySingleton<StreamExamsUseCase>(
    () => StreamExamsUseCase(repository),
  );
  getIt.registerLazySingleton<GetExamByIdUseCase>(
    () => GetExamByIdUseCase(examsRepository: repository),
  );
  getIt.registerLazySingleton<CreateExamUseCase>(
    () => CreateExamUseCase(examsRepository: repository),
  );
  getIt.registerLazySingleton<UpdateExamUseCase>(
    () => UpdateExamUseCase(examsRepository: repository),
  );
  getIt.registerLazySingleton<DeleteExamUseCase>(
    () => DeleteExamUseCase(examsRepository: repository),
  );
  getIt.registerLazySingleton<CreateExamQuestionUseCase>(
    () => CreateExamQuestionUseCase(examsRepository: repository),
  );
  getIt.registerLazySingleton<UpdateExamQuestionUseCase>(
    () => UpdateExamQuestionUseCase(examsRepository: repository),
  );
  getIt.registerLazySingleton<DeleteExamQuestionUseCase>(
    () => DeleteExamQuestionUseCase(examsRepository: repository),
  );
  getIt.registerLazySingleton<GetExamResultsUseCase>(
    () => GetExamResultsUseCase(examsRepository: repository),
  );
  getIt.registerLazySingleton<StreamExamResultsUseCase>(
    () => StreamExamResultsUseCase(examsRepository: repository),
  );
}

void _registerCubits(GetIt getIt) {
  getIt.registerFactory<ViewExamsCubit>(
    () => ViewExamsCubit(
      streamExamsUseCase: getIt<StreamExamsUseCase>(),
      getActiveGradesUseCase: getIt<GetActiveGradesUseCase>(),
    ),
  );

  getIt.registerFactory<AddExamCubit>(
    () => AddExamCubit(getActiveGradesUseCase: getIt<GetActiveGradesUseCase>()),
  );

  getIt.registerFactory<ExamResultsCubit>(
    () => ExamResultsCubit(
      getExamByIdUseCase: getIt<GetExamByIdUseCase>(),
      getExamResultsUseCase: getIt<GetExamResultsUseCase>(),
      streamExamResultsUseCase: getIt<StreamExamResultsUseCase>(),
    ),
  );
}
