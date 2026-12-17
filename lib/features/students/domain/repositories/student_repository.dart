import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_result_entity.dart';
import 'package:dartz/dartz.dart';

abstract class StudentRepository {
  Future<Either<AppErrorModel, List<StudentEntity>>> getStudents();
  Future<Either<AppErrorModel, StudentEntity>> getStudentById({
    required String studentId,
  });
  Future<Either<AppErrorModel, Unit>> updateStudent({
    required StudentEntity student,
  });
  Future<Either<AppErrorModel, Unit>> deleteStudent({
    required String studentId,
  });
  Future<Either<AppErrorModel, List<StudentResultEntity>>> getStudentResults({
    required String studentId,
    required String gradeId,
  });
}
