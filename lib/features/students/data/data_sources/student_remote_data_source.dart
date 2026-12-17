import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_result_model.dart';

abstract class StudentRemoteDataSource {
  Future<List<StudentModel>> getStudents();
  Future<StudentModel> getStudentById({required String studentId});

  Future<void> updateStudent({required StudentModel student});
  Future<void> deleteStudent({required String studentId});

  Future<List<StudentResultModel>> getStudentResults({
    required String studentId,
    required String gradeId,
  });
}
