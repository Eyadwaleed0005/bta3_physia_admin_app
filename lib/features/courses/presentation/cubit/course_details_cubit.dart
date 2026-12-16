import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/delete_course_use_case.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/get_course_by_id_use_case.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'course_details_state.dart';

class CourseDetailsCubit extends Cubit<CourseDetailsState> {
  CourseDetailsCubit({
    required GetCourseByIdUseCase getCourseByIdUseCase,
    required DeleteCourseUseCase deleteCourseUseCase,
    required GetActiveGradesUseCase getActiveGradesUseCase,
  }) : _getCourseByIdUseCase = getCourseByIdUseCase,
       _deleteCourseUseCase = deleteCourseUseCase,
       _getActiveGradesUseCase = getActiveGradesUseCase,
       super(const CourseDetailsState());

  final GetCourseByIdUseCase _getCourseByIdUseCase;
  final DeleteCourseUseCase _deleteCourseUseCase;
  final GetActiveGradesUseCase _getActiveGradesUseCase;

  String? _courseId;

  Future<void> load(String courseId) async {
    _courseId = courseId.trim();

    if (isClosed) return;

    emit(const CourseDetailsState());
    await _fetch();
  }

  Future<void> retry() async {
    if (isClosed || _courseId == null) return;

    emit(state.copyWith(status: CourseDetailsStatus.loading, clearError: true));
    await _fetch();
  }

  Future<void> refreshCourse() async {
    final String? courseId = _courseId;

    if (isClosed || courseId == null) return;

    final Either<AppErrorModel, CourseEntity> result =
        await _getCourseByIdUseCase(courseId: courseId);

    if (isClosed) return;

    result.fold(
      (AppErrorModel error) {
        if (!state.hasCourse) {
          emit(
            state.copyWith(
              status: CourseDetailsStatus.failure,
              errorMessage: error.message,
            ),
          );
        }
      },
      (CourseEntity course) => emit(
        state.copyWith(
          status: CourseDetailsStatus.success,
          course: course,
          clearError: true,
        ),
      ),
    );
  }

  Future<bool> deleteSelectedCourse() async {
    final CourseEntity? current = state.course;

    if (current == null || state.isDeleting) return false;

    emit(state.copyWith(isDeleting: true, clearError: true));

    final Either<AppErrorModel, Unit> result = await _deleteCourseUseCase(
      courseId: current.courseId,
    );

    if (isClosed) return false;

    return result.fold(
      (AppErrorModel error) {
        emit(state.copyWith(isDeleting: false, errorMessage: error.message));
        return false;
      },
      (_) {
        emit(const CourseDetailsState());
        return true;
      },
    );
  }

  Future<void> _fetch() async {
    final String? courseId = _courseId;

    if (courseId == null) return;

    final (course, grade) = await (
      _getCourseByIdUseCase(courseId: courseId),
      _getActiveGradesUseCase(),
    ).wait;

    final courseResult = course;
    final gradesResult = grade;

    if (isClosed) return;

    final List<GradeEntity> grades = gradesResult.fold(
      (AppErrorModel _) => const <GradeEntity>[],
      (List<GradeEntity> grades) => grades,
    );

    courseResult.fold(
      (AppErrorModel error) => emit(
        state.copyWith(
          status: CourseDetailsStatus.failure,
          grades: List<GradeEntity>.unmodifiable(grades),
          errorMessage: error.message,
        ),
      ),
      (CourseEntity course) => emit(
        state.copyWith(
          status: CourseDetailsStatus.success,
          course: course,
          grades: List<GradeEntity>.unmodifiable(grades),
          clearError: true,
        ),
      ),
    );
  }
}
