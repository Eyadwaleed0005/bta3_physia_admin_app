import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/core/errors/exceptions/firebase_remote_exception.dart';
import 'package:bta3_physia_admin/features/students/data/data_sources/student_remote_data_source.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_result_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/repositories/student_repository.dart';
import 'package:dartz/dartz.dart';

class StudentRepositoryImpl implements StudentRepository {
  const StudentRepositoryImpl({
    required StudentRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final StudentRemoteDataSource _remoteDataSource;

  @override
  Future<Either<AppErrorModel, List<StudentEntity>>> getStudents() {
    return _execute<List<StudentEntity>>(() async {
      final students = await _remoteDataSource.getStudents();

      return List<StudentEntity>.unmodifiable(students);
    });
  }

  @override
  Future<Either<AppErrorModel, StudentEntity>> getStudentById({
    required String studentId,
  }) {
    return _execute<StudentEntity>(() {
      return _remoteDataSource.getStudentById(studentId: studentId);
    });
  }

  @override
  Future<Either<AppErrorModel, Unit>> updateStudent({
    required StudentEntity student,
  }) {
    return _execute<Unit>(() async {
      final studentModel = StudentModel.fromEntity(student);

      await _remoteDataSource.updateStudent(student: studentModel);

      return unit;
    });
  }

  @override
  Future<Either<AppErrorModel, Unit>> deleteStudent({
    required String studentId,
  }) {
    return _execute<Unit>(() async {
      await _remoteDataSource.deleteStudent(studentId: studentId);

      return unit;
    });
  }

  @override
  Future<Either<AppErrorModel, List<StudentResultEntity>>> getStudentResults({
    required String studentId,
    required String gradeId,
  }) {
    return _execute<List<StudentResultEntity>>(() async {
      final results = await _remoteDataSource.getStudentResults(
        studentId: studentId,
        gradeId: gradeId,
      );

      return List<StudentResultEntity>.unmodifiable(
        results.map((result) => result.toEntity()),
      );
    });
  }

  Future<Either<AppErrorModel, T>> _execute<T>(
    Future<T> Function() operation,
  ) async {
    try {
      final result = await operation();

      return Right<AppErrorModel, T>(result);
    } on FirebaseRemoteException catch (error) {
      return Left<AppErrorModel, T>(error.errorModel);
    }
  }
}
