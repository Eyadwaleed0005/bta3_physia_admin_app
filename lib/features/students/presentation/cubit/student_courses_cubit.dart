import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/get_course_use_case.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/update_course_enrollment_use_case.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'student_courses_state.dart';

class StudentCoursesCubit extends Cubit<StudentCoursesState> {
  StudentCoursesCubit({
    required GetCoursesUseCase getCoursesUseCase,
    required GetActiveGradesUseCase getActiveGradesUseCase,
    required UpdateCourseEnrollmentUseCase updateCourseEnrollmentUseCase,
  }) : _getCoursesUseCase = getCoursesUseCase,
       _getActiveGradesUseCase = getActiveGradesUseCase,
       _updateCourseEnrollmentUseCase = updateCourseEnrollmentUseCase,
       super(const StudentCoursesState());

  final GetCoursesUseCase _getCoursesUseCase;
  final GetActiveGradesUseCase _getActiveGradesUseCase;
  final UpdateCourseEnrollmentUseCase _updateCourseEnrollmentUseCase;

  StudentEntity? _student;
  bool _isFetching = false;

  Future<void> load(StudentEntity student) async {
    if (isClosed) return;

    _student = student;

    emit(StudentCoursesState(student: student));

    await _fetch();
  }

  Future<void> retry() async {
    if (isClosed || _student == null) return;

    emit(
      state.copyWith(status: StudentCoursesStatus.loading, clearError: true),
    );

    await _fetch();
  }

  Future<bool> toggleCourseEnrollment({
    required String courseId,
    required bool isEnrolled,
  }) async {
    final StudentEntity? student = state.student;
    final String normalizedCourseId = courseId.trim();

    if (student == null || normalizedCourseId.isEmpty) return false;
    if (isClosed || state.isUpdatingCourse) return false;

    final CourseEntity? course = _courseById(normalizedCourseId);

    if (course == null) {
      emit(state.copyWith(errorMessage: 'تعذّر العثور على الكورس.'));
      return false;
    }

    if (course.gradeId.trim() != student.gradeId.trim()) {
      emit(
        state.copyWith(errorMessage: 'لا يمكن تفعيل كورس من صف دراسي مختلف.'),
      );
      return false;
    }

    emit(
      state.copyWith(
        isUpdatingCourse: true,
        updatingCourseId: normalizedCourseId,
        clearError: true,
      ),
    );

    final Either<AppErrorModel, Unit> result =
        await _updateCourseEnrollmentUseCase(
          courseId: normalizedCourseId,
          studentId: student.studentId,
          isEnrolled: isEnrolled,
        );

    if (isClosed) return false;

    return result.fold(
      (AppErrorModel error) {
        emit(
          state.copyWith(
            isUpdatingCourse: false,
            clearUpdatingCourse: true,
            errorMessage: error.message,
          ),
        );
        return false;
      },
      (_) {
        final Set<String> updatedCourseIds = <String>{
          ...student.activeCourseIds,
        };

        if (isEnrolled) {
          updatedCourseIds.add(normalizedCourseId);
        } else {
          updatedCourseIds.remove(normalizedCourseId);
        }

        emit(
          state.copyWith(
            isUpdatingCourse: false,
            clearUpdatingCourse: true,
            courses: List<CourseEntity>.unmodifiable(
              _withEnrollment(
                courses: state.courses,
                courseId: normalizedCourseId,
                studentId: student.studentId,
                isEnrolled: isEnrolled,
              ),
            ),
            student: student.copyWith(
              activeCourseIds: List<String>.unmodifiable(updatedCourseIds),
            ),
            clearError: true,
          ),
        );
        return true;
      },
    );
  }

  Future<void> _fetch() async {
    final StudentEntity? student = _student;

    if (isClosed || _isFetching || student == null) return;

    _isFetching = true;

    try {
      final (coursesResult, gradesResult) = await (
        _getCoursesUseCase(),
        _getActiveGradesUseCase(),
      ).wait;

      if (isClosed) return;

      final String gradeName = gradesResult.fold(
        (AppErrorModel _) => 'الصف الدراسي',
        (List<GradeEntity> grades) => _gradeNameOf(grades, student.gradeId),
      );

      coursesResult.fold(
        (AppErrorModel error) => emit(
          state.copyWith(
            status: StudentCoursesStatus.failure,
            gradeName: gradeName,
            errorMessage: error.message,
          ),
        ),
        (List<CourseEntity> courses) => emit(
          state.copyWith(
            status: StudentCoursesStatus.success,
            gradeName: gradeName,
            courses: List<CourseEntity>.unmodifiable(
              _paidCoursesForGrade(courses, student.gradeId),
            ),
            clearError: true,
          ),
        ),
      );
    } finally {
      _isFetching = false;
    }
  }

  List<CourseEntity> _paidCoursesForGrade(
    List<CourseEntity> courses,
    String gradeId,
  ) {
    final String normalizedGradeId = gradeId.trim();

    return courses
        .where(
          (CourseEntity course) =>
              course.gradeId.trim() == normalizedGradeId && course.isPaid,
        )
        .toList(growable: false);
  }

  String _gradeNameOf(List<GradeEntity> grades, String gradeId) {
    final String normalizedGradeId = gradeId.trim();

    for (final GradeEntity grade in grades) {
      if (grade.gradeId == normalizedGradeId) {
        return grade.name;
      }
    }

    return 'الصف الدراسي';
  }

  List<CourseEntity> _withEnrollment({
    required List<CourseEntity> courses,
    required String courseId,
    required String studentId,
    required bool isEnrolled,
  }) {
    return courses
        .map((CourseEntity course) {
          if (course.courseId != courseId) return course;

          final Set<String> studentIds = <String>{...course.studentsId};

          if (isEnrolled) {
            studentIds.add(studentId);
          } else {
            studentIds.remove(studentId);
          }

          return course.copyWith(
            studentsId: List<String>.unmodifiable(studentIds),
          );
        })
        .toList(growable: false);
  }

  CourseEntity? _courseById(String courseId) {
    for (final CourseEntity course in state.courses) {
      if (course.courseId == courseId) return course;
    }

    return null;
  }
}
