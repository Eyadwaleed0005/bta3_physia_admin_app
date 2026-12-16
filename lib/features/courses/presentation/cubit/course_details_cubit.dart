import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/delete_course_use_case.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/get_course_by_id_use_case.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/update_course_enrollment_use_case.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:bta3_physia_admin/features/students/data/models/dummy_students_data.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'course_details_state.dart';

class CourseDetailsCubit extends Cubit<CourseDetailsState> {
  CourseDetailsCubit({
    required GetCourseByIdUseCase getCourseByIdUseCase,
    required UpdateCourseEnrollmentUseCase updateCourseEnrollmentUseCase,
    required DeleteCourseUseCase deleteCourseUseCase,
    required GetActiveGradesUseCase getActiveGradesUseCase,
  }) : _getCourseByIdUseCase = getCourseByIdUseCase,
       _updateCourseEnrollmentUseCase = updateCourseEnrollmentUseCase,
       _deleteCourseUseCase = deleteCourseUseCase,
       _getActiveGradesUseCase = getActiveGradesUseCase,
       super(const CourseDetailsState());

  final GetCourseByIdUseCase _getCourseByIdUseCase;
  final UpdateCourseEnrollmentUseCase _updateCourseEnrollmentUseCase;
  final DeleteCourseUseCase _deleteCourseUseCase;
  final GetActiveGradesUseCase _getActiveGradesUseCase;

  bool _isStudentsFetching = false;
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

  // use dummy data until connect logic of students feature
  Future<void> loadStudentsForSearch() async {
    if (isClosed || _isStudentsFetching || state.students.isNotEmpty) return;

    _isStudentsFetching = true;
    emit(state.copyWith(isStudentsLoading: true, clearStudentsError: true));

    final Either<AppErrorModel, List<StudentModel>> result =
        await DummyStudentsData.load();

    _isStudentsFetching = false;

    if (isClosed) return;

    result.fold(
      (AppErrorModel error) => emit(
        state.copyWith(
          isStudentsLoading: false,
          studentsErrorMessage: error.message,
        ),
      ),
      (List<StudentModel> students) => emit(
        state.copyWith(
          isStudentsLoading: false,
          students: List<StudentModel>.unmodifiable(students),
          clearStudentsError: true,
        ),
      ),
    );
  }

  void updateSearchQuery(String query) {
    if (isClosed) return;

    emit(state.copyWith(searchQuery: query));
  }

  void clearSearch() => updateSearchQuery('');

  bool isStudentEnrolled(StudentModel student) {
    return state.isStudentEnrolled(student.id);
  }

  bool canStudentEnrolled(StudentModel student) {
    return state.canStudentEnrolled(student.gradeId);
  }

  String enrollmentLabel(StudentModel student) {
    final CourseEntity? current = state.course;

    if (current == null) return '';
    if (student.gradeId != current.grade) {
      return 'صف مختلف';
    }
    if (state.isStudentEnrolled(student.id)) {
      return 'مشترك بالفعل';
    }

    return 'غير مشترك';
  }

  CourseEnrollmentOutcome? validateEnrollment(StudentModel student) {
    final CourseEntity? current = state.course;

    if (current == null) return CourseEnrollmentOutcome.failure;
    if (student.gradeId != current.grade) {
      return CourseEnrollmentOutcome.gradeMismatch;
    }
    if (state.isStudentEnrolled(student.id)) {
      return CourseEnrollmentOutcome.alreadySubscribed;
    }

    return null;
  }

  Future<CourseEnrollmentOutcome> enroll(StudentModel student) async {
    final CourseEnrollmentOutcome? blocker = validateEnrollment(student);

    if (blocker != null) return blocker;

    final CourseEntity current = state.course!;
    final CourseEntity updatedCourse = current.copyWith(
      studentsId: <String>[...current.studentsId, student.id],
    );

    final bool updated = await _updateEnrollment(
      updatedCourse: updatedCourse,
      studentId: student.id,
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
