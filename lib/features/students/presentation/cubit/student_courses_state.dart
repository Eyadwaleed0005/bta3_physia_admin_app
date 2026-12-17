import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:equatable/equatable.dart';

enum StudentCoursesStatus { loading, success, failure }

class StudentCoursesState extends Equatable {
  const StudentCoursesState({
    this.status = StudentCoursesStatus.loading,
    this.student,
    this.gradeName = 'الصف الدراسي',
    this.courses = const <CourseEntity>[],
    this.isUpdatingCourse = false,
    this.updatingCourseId,
    this.errorMessage,
  });

  final StudentCoursesStatus status;
  final StudentEntity? student;
  final String gradeName;

  final List<CourseEntity> courses;

  final bool isUpdatingCourse;
  final String? updatingCourseId;

  final String? errorMessage;

  bool isCourseActive(String courseId) {
    final StudentEntity? currentStudent = student;
    final String normalizedCourseId = courseId.trim();

    if (currentStudent == null) return false;

    for (final CourseEntity course in courses) {
      if (course.courseId == normalizedCourseId) {
        return course.studentsId.contains(currentStudent.studentId);
      }
    }

    return currentStudent.activeCourseIds.contains(normalizedCourseId);
  }

  bool get isLoading => isUpdatingCourse;

  StudentCoursesState copyWith({
    StudentCoursesStatus? status,
    StudentEntity? student,
    String? gradeName,
    List<CourseEntity>? courses,
    bool? isUpdatingCourse,
    String? updatingCourseId,
    bool clearUpdatingCourse = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return StudentCoursesState(
      status: status ?? this.status,
      student: student ?? this.student,
      gradeName: gradeName ?? this.gradeName,
      courses: courses ?? this.courses,
      isUpdatingCourse: isUpdatingCourse ?? this.isUpdatingCourse,
      updatingCourseId: clearUpdatingCourse
          ? null
          : (updatingCourseId ?? this.updatingCourseId),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    student,
    gradeName,
    courses,
    isUpdatingCourse,
    updatingCourseId,
    errorMessage,
  ];
}
