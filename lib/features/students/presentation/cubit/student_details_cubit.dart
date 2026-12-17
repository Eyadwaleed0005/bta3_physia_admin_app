import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/use_case/delete_student_use_case.dart';
import 'package:bta3_physia_admin/features/students/domain/use_case/get_students_by_id_use_case.dart';
import 'package:bta3_physia_admin/features/students/domain/use_case/update_student_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'student_details_state.dart';

class StudentDetailsCubit extends Cubit<StudentDetailsState> {
  StudentDetailsCubit({
    required GetStudentsByIdUseCase getStudentsByIdUseCase,
    required GetActiveGradesUseCase getActiveGradesUseCase,
    required UpdateStudentUseCase updateStudentUseCase,
    required DeleteStudentUseCase deleteStudentUseCase,
  }) : _getStudentsByIdUseCase = getStudentsByIdUseCase,
       _getActiveGradesUseCase = getActiveGradesUseCase,
       _updateStudentUseCase = updateStudentUseCase,
       _deleteStudentUseCase = deleteStudentUseCase,
       super(const StudentDetailsState());

  final GetStudentsByIdUseCase _getStudentsByIdUseCase;
  final GetActiveGradesUseCase _getActiveGradesUseCase;
  final UpdateStudentUseCase _updateStudentUseCase;
  final DeleteStudentUseCase _deleteStudentUseCase;

  String? _studentId;

  bool _isLoadingDetails = false;

  Future<void> load(String studentId) async {
    if (isClosed || _isLoadingDetails) return;

    final String normalizedStudentId = studentId.trim();

    if (normalizedStudentId.isEmpty) return;

    _isLoadingDetails = true;
    emit(state.copyWith(status: StudentDetailsStatus.loading));
    _studentId = normalizedStudentId;

    emit(const StudentDetailsState());

    try {
      final (studentResult, gradesResult) = await (
        _getStudentsByIdUseCase(studentId: normalizedStudentId),
        _getActiveGradesUseCase(),
      ).wait;

      if (isClosed) return;

      final grades = gradesResult.fold(
        (AppErrorModel _) => const <GradeEntity>[],
        (List<GradeEntity> grades) => grades,
      );

      studentResult.fold(
        (AppErrorModel error) => emit(
          state.copyWith(
            status: StudentDetailsStatus.failure,
            errorMessage: error.message,
            availableGrades: List<GradeEntity>.unmodifiable(grades),
          ),
        ),
        (StudentEntity student) => emit(
          state.copyWith(
            status: StudentDetailsStatus.success,
            student: student,
            availableGrades: List<GradeEntity>.unmodifiable(grades),
            clearError: true,
          ),
        ),
      );
    } finally {
      _isLoadingDetails = false;
    }
  }

  Future<void> retry() async {
    final String? studentId = _studentId;

    if (studentId == null) return;

    await load(studentId);
  }

  Future<bool> changeGrade(String gradeId) async {
    final StudentEntity? student = state.student;
    final String normalizedGradeId = gradeId.trim();

    if (student == null || normalizedGradeId.isEmpty) return false;
    if (student.gradeId == normalizedGradeId) return false;

    return _saveStudent(updated: student.copyWith(gradeId: normalizedGradeId));
  }

  Future<bool> toggleAccountStatus() async {
    final StudentEntity? student = state.student;

    if (student == null) return false;

    return _saveStudent(
      updated: student.copyWith(isLoggedIn: !student.isLoggedIn),
    );
  }

  Future<StudentDeleteOutcome> deleteStudent() async {
    final StudentEntity? student = state.student;

    if (student == null || isClosed || state.isDeletingStudent) {
      return StudentDeleteOutcome.failure;
    }

    emit(state.copyWith(isDeletingStudent: true, clearError: true));

    final result = await _deleteStudentUseCase(studentId: student.studentId);

    if (isClosed) return StudentDeleteOutcome.failure;

    return result.fold(
      (AppErrorModel error) {
        emit(
          state.copyWith(isDeletingStudent: false, errorMessage: error.message),
        );
        return StudentDeleteOutcome.failure;
      },
      (_) {
        emit(state.copyWith(isDeletingStudent: false, clearError: true));
        return StudentDeleteOutcome.deleted;
      },
    );
  }

  Future<bool> _saveStudent({required StudentEntity updated}) async {
    if (isClosed || state.isSavingStudent) return false;

    emit(state.copyWith(isSavingStudent: true, clearError: true));

    final result = await _updateStudentUseCase(student: updated);

    if (isClosed) return false;

    return result.fold(
      (AppErrorModel error) {
        emit(
          state.copyWith(isSavingStudent: false, errorMessage: error.message),
        );
        return false;
      },
      (_) {
        emit(
          state.copyWith(
            student: updated,
            isSavingStudent: false,
            clearError: true,
          ),
        );
        return true;
      },
    );
  }
}
