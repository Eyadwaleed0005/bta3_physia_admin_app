import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_result_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/use_case/get_student_results_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'student_results_state.dart';

class StudentResultsCubit extends Cubit<StudentResultsState> {
  StudentResultsCubit({
    required GetStudentResultsUseCase getStudentResultsUseCase,
  }) : _getStudentResultsUseCase = getStudentResultsUseCase,
       super(const StudentResultsState());

  final GetStudentResultsUseCase _getStudentResultsUseCase;

  StudentEntity? _student;
  bool _isFetching = false;

  Future<void> load(StudentEntity student) async {
    if (isClosed) return;

    _student = student;

    emit(StudentResultsState(student: student));

    await _fetch();
  }

  Future<void> retry() async {
    if (isClosed || _student == null) return;

    emit(
      state.copyWith(status: StudentResultsStatus.loading, clearError: true),
    );

    await _fetch();
  }

  Future<void> _fetch() async {
    final StudentEntity? student = _student;

    if (isClosed || _isFetching || student == null) return;

    _isFetching = true;

    try {
      final result = await _getStudentResultsUseCase(
        studentId: student.studentId,
        gradeId: student.gradeId,
      );

      if (isClosed) return;

      result.fold(
        (AppErrorModel error) => emit(
          state.copyWith(
            status: StudentResultsStatus.failure,
            errorMessage: error.message,
          ),
        ),
        (List<StudentResultEntity> results) => emit(
          state.copyWith(
            status: StudentResultsStatus.success,
            results: List<StudentResultEntity>.unmodifiable(results),
            clearError: true,
          ),
        ),
      );
    } finally {
      _isFetching = false;
    }
  }
}
