import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/get_course_by_id_use_case.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/update_course_enrollment_use_case.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/use_case/get_students_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'course_subscription_state.dart';

class CourseSubscriptionCubit extends Cubit<CourseSubscriptionState> {
  CourseSubscriptionCubit({
    required GetCourseByIdUseCase getCourseByIdUseCase,
    required GetActiveGradesUseCase getActiveGradesUseCase,
    required UpdateCourseEnrollmentUseCase updateCourseEnrollmentUseCase,
    required GetStudentsUseCase getStudentsUseCase,
  }) : _getCourseByIdUseCase = getCourseByIdUseCase,
       _getActiveGradesUseCase = getActiveGradesUseCase,
       _updateCourseEnrollmentUseCase = updateCourseEnrollmentUseCase,
       _getStudentsUseCase = getStudentsUseCase,
       super(const CourseSubscriptionState());

  final GetCourseByIdUseCase _getCourseByIdUseCase;
  final GetActiveGradesUseCase _getActiveGradesUseCase;
  final UpdateCourseEnrollmentUseCase _updateCourseEnrollmentUseCase;
  final GetStudentsUseCase _getStudentsUseCase;

  bool _isStudentsFetching = false;
  String? _courseId;

  Future<void> load(String courseId) async {
    _courseId = courseId.trim();

    if (isClosed) return;

    emit(const CourseSubscriptionState());
    await _fetch();
  }

  Future<void> retry() async {
    if (isClosed || _courseId == null) return;

    emit(const CourseSubscriptionState());
    await _fetch();
  }

  void updateSearchQuery(String query) {
    if (isClosed) return;

    emit(state.copyWith(searchQuery: query));
  }

  void clearSearch() => updateSearchQuery('');

  Future<void> loadStudentsForSearch() async {
    if (isClosed || _isStudentsFetching || state.students.isNotEmpty) return;

    _isStudentsFetching = true;
    emit(state.copyWith(isStudentsLoading: true, clearStudentsError: true));

    final result = await _getStudentsUseCase();

    _isStudentsFetching = false;

    if (isClosed) return;

    result.fold(
      (AppErrorModel error) => emit(
        state.copyWith(
          isStudentsLoading: false,
          studentsErrorMessage: error.message,
        ),
      ),
      (List<StudentEntity> students) => emit(
        state.copyWith(
          isStudentsLoading: false,
          students: List<StudentEntity>.unmodifiable(students),
          clearStudentsError: true,
        ),
      ),
    );
  }

  bool isStudentEnrolled(StudentEntity student) {
    return state.isStudentEnrolled(student.studentId);
  }

  bool canStudentEnrolled(StudentEntity student) {
    return state.canStudentEnrolled(student.gradeId);
  }

  String enrollmentLabel(StudentEntity student) {
    final CourseEntity? current = state.course;

    if (current == null) return '';
    if (student.gradeId != current.gradeId) {
      return 'صف مختلف';
    }
    if (state.isStudentEnrolled(student.studentId)) {
      return 'مشترك بالفعل';
    }

    return 'غير مشترك';
  }

  CourseEnrollmentOutcome? validateEnrollment(StudentEntity student) {
    final CourseEntity? current = state.course;

    if (current == null) return CourseEnrollmentOutcome.failure;
    if (student.gradeId != current.gradeId) {
      return CourseEnrollmentOutcome.gradeMismatch;
    }
    if (state.isStudentEnrolled(student.studentId)) {
      return CourseEnrollmentOutcome.alreadySubscribed;
    }

    return null;
  }

  Future<CourseEnrollmentOutcome> enroll(StudentEntity student) async {
    final CourseEnrollmentOutcome? blocker = validateEnrollment(student);

    if (blocker != null) return blocker;

    final CourseEntity current = state.course!;
    final CourseEntity updatedCourse = current.copyWith(
      studentsId: <String>[...current.studentsId, student.studentId],
    );

    final bool updated = await _updateEnrollment(
      updatedCourse: updatedCourse,
      studentId: student.studentId,
      isEnrolled: true,
    );

    return updated
        ? CourseEnrollmentOutcome.enrolled
        : CourseEnrollmentOutcome.failure;
  }

  Future<bool> unenroll(String studentId) async {
    final CourseEntity? current = state.course;

    if (current == null) return false;

    final CourseEntity updatedCourse = current.copyWith(
      studentsId: current.studentsId
          .where((String id) => id != studentId)
          .toList(growable: false),
    );

    return _updateEnrollment(
      updatedCourse: updatedCourse,
      studentId: studentId,
      isEnrolled: false,
    );
  }

  Future<bool> _updateEnrollment({
    required CourseEntity updatedCourse,
    required String studentId,
    required bool isEnrolled,
  }) async {
    if (isClosed || state.isUpdatingSubscription) return false;

    emit(state.copyWith(isUpdatingSubscription: true, clearError: true));

    final Either<AppErrorModel, Unit> result =
        await _updateCourseEnrollmentUseCase(
          courseId: updatedCourse.courseId,
          studentId: studentId,
          isEnrolled: isEnrolled,
        );

    if (isClosed) return false;

    return result.fold(
      (AppErrorModel error) {
        emit(
          state.copyWith(
            isUpdatingSubscription: false,
            errorMessage: error.message,
          ),
        );
        return false;
      },
      (_) {
        emit(
          state.copyWith(
            isUpdatingSubscription: false,
            course: updatedCourse,
            clearError: true,
          ),
        );
        return true;
      },
    );
  }

  Future<void> _fetch() async {
    final String? courseId = _courseId;

    if (courseId == null) return;

    final (courseResult, gradesResult, studentsResult) = await (
      _getCourseByIdUseCase(courseId: courseId),
      _getActiveGradesUseCase(),
      _getStudentsUseCase(),
    ).wait;

    if (isClosed) return;

    final List<GradeEntity> grades = gradesResult.fold(
      (AppErrorModel _) => const <GradeEntity>[],
      (List<GradeEntity> grades) => grades,
    );

    final (
      List<StudentEntity> students,
      String? studentsErrorMessage,
    ) = studentsResult.fold(
      (AppErrorModel error) => (const <StudentEntity>[], error.message),
      (List<StudentEntity> students) => (students, null),
    );

    courseResult.fold(
      (AppErrorModel error) => emit(
        state.copyWith(
          status: CourseSubscriptionStatus.failure,
          grades: List<GradeEntity>.unmodifiable(grades),
          students: List<StudentEntity>.unmodifiable(students),
          studentsErrorMessage: studentsErrorMessage,
          errorMessage: error.message,
        ),
      ),
      (CourseEntity course) => emit(
        state.copyWith(
          status: CourseSubscriptionStatus.success,
          course: course,
          grades: List<GradeEntity>.unmodifiable(grades),
          students: List<StudentEntity>.unmodifiable(students),
          studentsErrorMessage: studentsErrorMessage,
          clearStudentsError: studentsErrorMessage == null,
          clearError: true,
        ),
      ),
    );
  }
}
