import 'package:bta3_physia_admin/core/connection/network/network_info.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/get_course_use_case.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/update_course_enrollment_use_case.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:bta3_physia_admin/features/students/data/data_sources/firebase_student_remote_data_source.dart';
import 'package:bta3_physia_admin/features/students/data/data_sources/student_remote_data_source.dart';
import 'package:bta3_physia_admin/features/students/data/repositories/student_repository_impl.dart';
import 'package:bta3_physia_admin/features/students/domain/repositories/student_repository.dart';
import 'package:bta3_physia_admin/features/students/domain/use_case/delete_student_use_case.dart';
import 'package:bta3_physia_admin/features/students/domain/use_case/get_student_results_use_case.dart';
import 'package:bta3_physia_admin/features/students/domain/use_case/get_students_by_id_use_case.dart';
import 'package:bta3_physia_admin/features/students/domain/use_case/get_students_use_case.dart';
import 'package:bta3_physia_admin/features/students/domain/use_case/update_student_use_case.dart';
import 'package:bta3_physia_admin/features/students/presentation/cubit/student_courses_cubit.dart';
import 'package:bta3_physia_admin/features/students/presentation/cubit/student_details_cubit.dart';
import 'package:bta3_physia_admin/features/students/presentation/cubit/student_results_cubit.dart';
import 'package:bta3_physia_admin/features/students/presentation/cubit/students_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

void registerStudentsDependencies(GetIt getIt) {
  _registerDataSources(getIt);
  _registerRepositories(getIt);
  _registerUseCases(getIt);
  _registerCubits(getIt);
}

void _registerDataSources(GetIt getIt) {
  getIt.registerLazySingleton<StudentRemoteDataSource>(
    () => FirebaseStudentRemoteDataSource(
      firebaseFirestore: getIt<FirebaseFirestore>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
}

void _registerRepositories(GetIt getIt) {
  getIt.registerLazySingleton<StudentRepository>(
    () => StudentRepositoryImpl(
      remoteDataSource: getIt<StudentRemoteDataSource>(),
    ),
  );
}

void _registerUseCases(GetIt getIt) {
  final StudentRepository repository = getIt<StudentRepository>();

  getIt.registerLazySingleton<GetStudentsUseCase>(
    () => GetStudentsUseCase(studentRepository: repository),
  );
  getIt.registerLazySingleton<GetStudentsByIdUseCase>(
    () => GetStudentsByIdUseCase(studentRepository: repository),
  );
  getIt.registerLazySingleton<UpdateStudentUseCase>(
    () => UpdateStudentUseCase(studentRepository: repository),
  );
  getIt.registerLazySingleton<DeleteStudentUseCase>(
    () => DeleteStudentUseCase(studentRepository: repository),
  );
  getIt.registerLazySingleton<GetStudentResultsUseCase>(
    () => GetStudentResultsUseCase(studentRepository: repository),
  );
}

void _registerCubits(GetIt getIt) {
  getIt.registerFactory<StudentsCubit>(
    () => StudentsCubit(
      getStudentsUseCase: getIt<GetStudentsUseCase>(),
      getActiveGradesUseCase: getIt<GetActiveGradesUseCase>(),
    ),
  );
  getIt.registerFactory<StudentDetailsCubit>(
    () => StudentDetailsCubit(
      getStudentsByIdUseCase: getIt<GetStudentsByIdUseCase>(),
      getActiveGradesUseCase: getIt<GetActiveGradesUseCase>(),
      updateStudentUseCase: getIt<UpdateStudentUseCase>(),
      deleteStudentUseCase: getIt<DeleteStudentUseCase>(),
    ),
  );
  getIt.registerFactory<StudentCoursesCubit>(
    () => StudentCoursesCubit(
      getCoursesUseCase: getIt<GetCoursesUseCase>(),
      getActiveGradesUseCase: getIt<GetActiveGradesUseCase>(),
      updateCourseEnrollmentUseCase: getIt<UpdateCourseEnrollmentUseCase>(),
    ),
  );
  getIt.registerFactory<StudentResultsCubit>(
    () => StudentResultsCubit(
      getStudentResultsUseCase: getIt<GetStudentResultsUseCase>(),
    ),
  );
}
