import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/repositories/student_repository.dart';
import 'package:dartz/dartz.dart';

class UpdateStudentUseCase {
  final StudentRepository _studentRepository;
  const UpdateStudentUseCase({required StudentRepository studentRepository})
    : _studentRepository = studentRepository;

  Future<Either<AppErrorModel, Unit>> call({
    required StudentEntity student,
  }) {
    return _studentRepository.updateStudent(student: student);
  }
}
