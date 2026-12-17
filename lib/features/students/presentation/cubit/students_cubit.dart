import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/use_case/get_students_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'students_state.dart';

class StudentsCubit extends Cubit<StudentsState> {
  final GetStudentsUseCase _getStudentsUseCase;
  final GetActiveGradesUseCase _getActiveGradesUseCase;

  bool _isFetching = false;
  bool _isLoadingGrades = false;

  StudentsCubit({
    required GetStudentsUseCase getStudentsUseCase,
    required GetActiveGradesUseCase getActiveGradesUseCase,
  }) : _getStudentsUseCase = getStudentsUseCase,
       _getActiveGradesUseCase = getActiveGradesUseCase,
       super(const StudentsState());

  Future<void> load() => _fetch();

  Future<void> refresh() => _fetch();

  Future<void> _fetch() async {
    if (isClosed || _isFetching) return;

    _isFetching = true;

    emit(
      state.copyWith(
        status: StudentsStatus.loading,
        isGradesLoading: true,
        clearError: true,
        clearGradesError: true,
      ),
    );

    try {
      final (studentsResult, gradesResult) = await (
        _getStudentsUseCase(),
        _getActiveGradesUseCase(),
      ).wait;

      if (isClosed) return;

      final List<GradeEntity> grades = gradesResult.fold(
        (AppErrorModel error) => const [],
        (List<GradeEntity> grades) => grades,
      );

      studentsResult.fold(
        (AppErrorModel error) => emit(
          state.copyWith(
            status: StudentsStatus.failure,
            errorMessage: error.message,
            availableGrades: List<GradeEntity>.unmodifiable(grades),
            isGradesLoading: false,
            isRefreshing: false,
            gradesErrorMessage: error.message,
            clearGradesError: false,
          ),
        ),
        (List<StudentEntity> students) => emit(
          state.copyWith(
            status: students.isEmpty
                ? StudentsStatus.empty
                : StudentsStatus.success,
            students: List<StudentEntity>.unmodifiable(students),
            availableGrades: List<GradeEntity>.unmodifiable(grades),
            isGradesLoading: false,
            isRefreshing: false,
            clearError: true,
            clearGradesError: true,
          ),
        ),
      );
    } finally {
      _isFetching = false;
    }
  }

  Future<void> loadGrades() async {
    if (isClosed || _isLoadingGrades) return;

    _isLoadingGrades = true;

    emit(state.copyWith(isGradesLoading: true, clearGradesError: true));

    try {
      final result = await _getActiveGradesUseCase();

      if (isClosed) return;

      result.fold(
        (AppErrorModel error) => emit(
          state.copyWith(
            isGradesLoading: false,
            gradesErrorMessage: error.message,
          ),
        ),
        (List<GradeEntity> grades) => emit(
          state.copyWith(
            isGradesLoading: false,
            availableGrades: List<GradeEntity>.unmodifiable(grades),
            clearGradesError: true,
          ),
        ),
      );
    } finally {
      _isLoadingGrades = false;
    }
  }

  void updateQuery(String query) {
    emit(
      state.copyWith(
        query: query,
        visibleCount: StudentsState.pageSize,
        clearError: true,
      ),
    );
  }

  void clearSearch() => updateQuery('');

  void loadMore() {
    emit(
      state.copyWith(visibleCount: state.visibleCount + StudentsState.pageSize),
    );
  }

  void selectGrade(GradeEntity? grade) {
    emit(
      state.copyWith(
        gradeFilter: grade,
        clearGradeFilter: grade == null,
        visibleCount: StudentsState.pageSize,
      ),
    );
  }
}
