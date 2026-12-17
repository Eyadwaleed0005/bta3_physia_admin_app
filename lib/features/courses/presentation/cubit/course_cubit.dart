import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/get_course_use_case.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'course_state.dart';

class CourseCubit extends Cubit<CourseState> {
  CourseCubit({
    required GetCoursesUseCase getCoursesUseCase,
    required GetActiveGradesUseCase getActiveGradesUseCase,
  }) : _getCoursesUseCase = getCoursesUseCase,
       _getActiveGradesUseCase = getActiveGradesUseCase,
       super(const CourseState());

  final GetCoursesUseCase _getCoursesUseCase;
  final GetActiveGradesUseCase _getActiveGradesUseCase;

  bool _isFetching = false;

  Future<void> load() async {
    if (isClosed || _isFetching) return;

    await _fetch();
  }

  Future<void> refresh() async {
    if (isClosed || _isFetching) return;

    await _fetch();
  }

  void selectFilter(CourseListFilter filter) {
    if (isClosed || state.selectedFilter == filter) return;

    emit(state.copyWith(selectedFilter: filter));
  }

  Future<void> _fetch() async {
    _isFetching = true;
    emit(state.copyWith(status: CoursesStatus.loading, clearError: true));

    final (courses, grade) = await (
      // record + .wait : better for parallel requests with type of future
      _getCoursesUseCase(), // run in same time
      _getActiveGradesUseCase(), // run in same time
    ).wait;

    final coursesResult = courses;
    final gradesResult = grade;

    if (isClosed) {
      _isFetching = false;
      return;
    }

    final List<GradeEntity> grades = gradesResult.fold(
      (AppErrorModel _) => const <GradeEntity>[],
      (List<GradeEntity> grades) => grades,
    );

    coursesResult.fold(
      (AppErrorModel error) => emit(
        state.copyWith(
          status: CoursesStatus.failure,
          grades: List<GradeEntity>.unmodifiable(grades),
          isRefreshing: false,
          errorMessage: error.message,
        ),
      ),
      (List<CourseEntity> courses) => emit(
        CourseState(
          status: courses.isEmpty ? CoursesStatus.empty : CoursesStatus.success,
          courses: List<CourseEntity>.unmodifiable(courses),
          grades: List<GradeEntity>.unmodifiable(grades),
          selectedFilter: state.selectedFilter,
        ),
      ),
    );

    _isFetching = false;
  }
}
