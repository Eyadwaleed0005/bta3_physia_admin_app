import 'package:equatable/equatable.dart';

import '../../data/models/courses_overview_model.dart';
import '../../data/models/students_overview_model.dart';

enum HomeSectionStatus { loading, success, empty, failure }

class HomeState extends Equatable {
  const HomeState({
    this.studentsStatus = HomeSectionStatus.loading,
    this.coursesStatus = HomeSectionStatus.loading,
    this.students,
    this.courses,
    this.studentsErrorMessage,
    this.coursesErrorMessage,
    this.isRefreshing = false,
  });

  final HomeSectionStatus studentsStatus;
  final HomeSectionStatus coursesStatus;
  final StudentsOverviewModel? students;
  final CoursesOverviewModel? courses;
  final String? studentsErrorMessage;
  final String? coursesErrorMessage;
  final bool isRefreshing;

  bool get hasStudents => students != null;

  bool get hasCourses => courses != null;

  bool get isInitialLoading =>
      studentsStatus == HomeSectionStatus.loading &&
      coursesStatus == HomeSectionStatus.loading;

  HomeState copyWith({
    HomeSectionStatus? studentsStatus,
    HomeSectionStatus? coursesStatus,
    StudentsOverviewModel? students,
    CoursesOverviewModel? courses,
    String? studentsErrorMessage,
    String? coursesErrorMessage,
    bool clearStudentsError = false,
    bool clearCoursesError = false,
    bool? isRefreshing,
  }) {
    return HomeState(
      studentsStatus: studentsStatus ?? this.studentsStatus,
      coursesStatus: coursesStatus ?? this.coursesStatus,
      students: students ?? this.students,
      courses: courses ?? this.courses,
      studentsErrorMessage: clearStudentsError
          ? null
          : (studentsErrorMessage ?? this.studentsErrorMessage),
      coursesErrorMessage: clearCoursesError
          ? null
          : (coursesErrorMessage ?? this.coursesErrorMessage),
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [
    studentsStatus,
    coursesStatus,
    students,
    courses,
    studentsErrorMessage,
    coursesErrorMessage,
    isRefreshing,
  ];
}
