import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/repositories/student_repository.dart';
import 'package:dartz/dartz.dart';

class GetStudentsByIdUseCase {
  final StudentRepository _studentRepository;
  const GetStudentsByIdUseCase({required StudentRepository studentRepository})
    : _studentRepository = studentRepository;

  Future<Either<AppErrorModel, StudentEntity>> call({
    required String studentId,
  }) {
    return _studentRepository.getStudentById(studentId: studentId);
  }
}
