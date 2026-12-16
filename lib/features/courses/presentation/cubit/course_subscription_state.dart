import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:equatable/equatable.dart';

enum CourseSubscriptionStatus { loading, success, failure }

enum CourseEnrollmentOutcome {
  enrolled,
  gradeMismatch,
  alreadySubscribed,
  failure,
}

enum CourseSearchStatus {
  idle,
  loading,
  results,
  noResults,
  noStudents,
  failure,
}

class CourseSubscriptionState extends Equatable {
  const CourseSubscriptionState({
    this.status = CourseSubscriptionStatus.loading,
    this.course,
    this.grades = const <GradeEntity>[],
    this.errorMessage,
    this.students = const <StudentModel>[],
    this.isStudentsLoading = false,
    this.studentsErrorMessage,
    this.searchQuery = '',
    this.isUpdatingSubscription = false,
  });

  final CourseSubscriptionStatus status;
  final CourseEntity? course;
  final List<GradeEntity> grades;
  final String? errorMessage;

  final List<StudentModel> students;
  final bool isStudentsLoading;
  final String? studentsErrorMessage;
  final String searchQuery;
  final bool isUpdatingSubscription;

  bool get hasCourse => course != null;

  int get subscriberCount => course?.subscriberCount ?? 0;

  String get gradeLabel {
    final CourseEntity? currentCourse = course;

    if (currentCourse == null) return 'الصف الدراسي';

    final String gradeId = currentCourse.grade.trim();

    for (final GradeEntity grade in grades) {
      if (grade.gradeId == gradeId) {
        return grade.name;
      }
    }

    return 'الصف الدراسي';
  }

  bool get hasQuery => searchQuery.trim().isNotEmpty;

  bool isStudentEnrolled(String studentId) {
    final CourseEntity? currentCourse = course;

    if (currentCourse == null) return false;

    return currentCourse.studentsId.contains(studentId);
  }

  bool canStudentEnrolled(String gradeId) {
    final CourseEntity? currentCourse = course;

    if (currentCourse == null) return false;

    return currentCourse.grade == gradeId;
  }

  StudentModel? studentById(String studentId) {
    for (final StudentModel student in students) {
      if (student.id == studentId) return student;
    }

    return null;
  }

  List<StudentModel> get searchResults {
    final String query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) return const <StudentModel>[];

    return students
        .where(
          (StudentModel student) =>
              student.name.toLowerCase().contains(query) ||
              student.email.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  CourseSearchStatus get searchStatus {
    if (studentsErrorMessage != null) return CourseSearchStatus.failure;
    if (isStudentsLoading) return CourseSearchStatus.loading;
    if (!hasQuery) return CourseSearchStatus.idle;
    if (students.isEmpty) return CourseSearchStatus.noStudents;
    if (searchResults.isEmpty) return CourseSearchStatus.noResults;

    return CourseSearchStatus.results;
  }

  CourseSubscriptionState copyWith({
    CourseSubscriptionStatus? status,
    CourseEntity? course,
    bool clearCourse = false,
    List<GradeEntity>? grades,
    String? errorMessage,
    bool clearError = false,
    List<StudentModel>? students,
    bool? isStudentsLoading,
    String? studentsErrorMessage,
    bool clearStudentsError = false,
    String? searchQuery,
    bool? isUpdatingSubscription,
  }) {
    return CourseSubscriptionState(
      status: status ?? this.status,
      course: clearCourse ? null : (course ?? this.course),
      grades: grades ?? this.grades,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      students: students ?? this.students,
      isStudentsLoading: isStudentsLoading ?? this.isStudentsLoading,
      studentsErrorMessage: clearStudentsError
          ? null
          : (studentsErrorMessage ?? this.studentsErrorMessage),
      searchQuery: searchQuery ?? this.searchQuery,
      isUpdatingSubscription:
          isUpdatingSubscription ?? this.isUpdatingSubscription,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    course,
    grades,
    errorMessage,
    students,
    isStudentsLoading,
    studentsErrorMessage,
    searchQuery,
    isUpdatingSubscription,
  ];
}
