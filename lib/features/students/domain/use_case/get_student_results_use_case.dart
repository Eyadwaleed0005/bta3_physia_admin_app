import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_result_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/repositories/student_repository.dart';
import 'package:dartz/dartz.dart';

class GetStudentResultsUseCase {
  final StudentRepository _studentRepository;
  const GetStudentResultsUseCase({
    required StudentRepository studentRepository,
  }) : _studentRepository = studentRepository;

  Future<Either<AppErrorModel, List<StudentResultEntity>>> call({
    required String studentId,
    required String gradeId,
  }) {
    return _studentRepository.getStudentResults(
      studentId: studentId,
      gradeId: gradeId,
    );
  }
}
