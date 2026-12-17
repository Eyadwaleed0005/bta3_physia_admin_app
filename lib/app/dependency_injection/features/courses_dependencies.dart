import 'package:bta3_physia_admin/core/connection/network/network_info.dart';
import 'package:bta3_physia_admin/core/firebase/storage/storage_service.dart';
import 'package:bta3_physia_admin/features/courses/data/data_sources/courses_remote_data_source.dart';
import 'package:bta3_physia_admin/features/courses/data/data_sources/firebase_courses_remote_data_source.dart';
import 'package:bta3_physia_admin/features/courses/data/repositories/courses_repository_impl.dart';
import 'package:bta3_physia_admin/features/courses/data/services/course_deletion_service.dart';
import 'package:bta3_physia_admin/features/courses/domain/repositories/courses_repository.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/create_course_use_case.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/delete_course_use_case.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/get_course_by_id_use_case.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/get_course_use_case.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/update_course_enrollment_use_case.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/update_course_use_case.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/add_course_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_subscription_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/edit_course_cubit.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:bta3_physia_admin/features/students/domain/use_case/get_students_use_case.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

void registerCoursesDependencies(GetIt getIt) {
  _registerDataSources(getIt);
  _registerRepositories(getIt);
  _registerUseCases(getIt);
  _registerCubits(getIt);
}

void _registerDataSources(GetIt getIt) {
  getIt.registerLazySingleton<CourseDeletionService>(
    () => CourseDeletionService(
      firebaseFirestore: getIt<FirebaseFirestore>(),
      storageService: getIt<StorageService>(),
    ),
  );

  getIt.registerLazySingleton<CoursesRemoteDataSource>(
    () => FirebaseCoursesRemoteDataSource(
      firebaseFirestore: getIt<FirebaseFirestore>(),
      storageService: getIt<StorageService>(),
      networkInfo: getIt<NetworkInfo>(),
      courseDeletionService: getIt<CourseDeletionService>(),
    ),
  );
}

void _registerRepositories(GetIt getIt) {
  getIt.registerLazySingleton<CoursesRepository>(
    () => CoursesRepositoryImpl(
      remoteDataSource: getIt<CoursesRemoteDataSource>(),
    ),
  );
}

void _registerUseCases(GetIt getIt) {
  final CoursesRepository repository = getIt<CoursesRepository>();

  getIt.registerLazySingleton<GetCoursesUseCase>(
    () => GetCoursesUseCase(repository: repository),
  );
  getIt.registerLazySingleton<GetCourseByIdUseCase>(
    () => GetCourseByIdUseCase(repository: repository),
  );
  getIt.registerLazySingleton<CreateCourseUseCase>(
    () => CreateCourseUseCase(repository: repository),
  );
  getIt.registerLazySingleton<UpdateCourseUseCase>(
    () => UpdateCourseUseCase(repository: repository),
  );
  getIt.registerLazySingleton<DeleteCourseUseCase>(
    () => DeleteCourseUseCase(repository: repository),
  );
  getIt.registerLazySingleton<UpdateCourseEnrollmentUseCase>(
    () => UpdateCourseEnrollmentUseCase(repository: repository),
  );
}

void _registerCubits(GetIt getIt) {
  getIt.registerFactory<CourseCubit>(
    () => CourseCubit(
      getCoursesUseCase: getIt<GetCoursesUseCase>(),
      getActiveGradesUseCase: getIt<GetActiveGradesUseCase>(),
    ),
  );

  getIt.registerFactory<CourseDetailsCubit>(
    () => CourseDetailsCubit(
      getCourseByIdUseCase: getIt<GetCourseByIdUseCase>(),
      deleteCourseUseCase: getIt<DeleteCourseUseCase>(),
      getActiveGradesUseCase: getIt<GetActiveGradesUseCase>(),
    ),
  );

  getIt.registerFactory<CourseSubscriptionCubit>(
    () => CourseSubscriptionCubit(
      getCourseByIdUseCase: getIt<GetCourseByIdUseCase>(),
      getActiveGradesUseCase: getIt<GetActiveGradesUseCase>(),
      updateCourseEnrollmentUseCase: getIt<UpdateCourseEnrollmentUseCase>(),
      getStudentsUseCase: getIt<GetStudentsUseCase>(),
    ),
  );

  getIt.registerFactory<AddCourseCubit>(
    () => AddCourseCubit(
      createCourseUseCase: getIt<CreateCourseUseCase>(),
      getActiveGradesUseCase: getIt<GetActiveGradesUseCase>(),
    ),
  );

  getIt.registerFactory<EditCourseCubit>(
    () => EditCourseCubit(
      getCourseByIdUseCase: getIt<GetCourseByIdUseCase>(),
      updateCourseUseCase: getIt<UpdateCourseUseCase>(),
      getActiveGradesUseCase: getIt<GetActiveGradesUseCase>(),
    ),
  );
}
