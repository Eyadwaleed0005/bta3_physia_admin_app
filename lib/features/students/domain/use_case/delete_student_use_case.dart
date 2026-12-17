import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/students/domain/repositories/student_repository.dart';
import 'package:dartz/dartz.dart';

class DeleteStudentUseCase {
  final StudentRepository _studentRepository;
  const DeleteStudentUseCase({required StudentRepository studentRepository})
    : _studentRepository = studentRepository;

  Future<Either<AppErrorModel, Unit>> call({required String studentId}) {
    return _studentRepository.deleteStudent(studentId: studentId);
  }
}
