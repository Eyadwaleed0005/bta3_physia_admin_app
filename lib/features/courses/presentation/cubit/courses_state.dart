import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:equatable/equatable.dart';

enum CoursesStatus { loading, success, empty, failure }

class CoursesState extends Equatable {
  const CoursesState({
    this.status = CoursesStatus.loading,
    this.courses = const <CourseModel>[],
    this.selectedAccess = CourseAccess.paid,
    this.isRefreshing = false,
    this.errorMessage,
  });

  final CoursesStatus status;
  final List<CourseModel> courses;
  final CourseAccess selectedAccess;
  final bool isRefreshing;
  final String? errorMessage;

  bool get hasCourses => courses.isNotEmpty;

  List<CourseModel> get visibleCourses {
    return courses
        .where((CourseModel course) => course.access == selectedAccess)
        .toList(growable: false);
  }

  String get sectionTitle => selectedAccess == CourseAccess.paid
      ? 'الكورسات المدفوعة'
      : 'الكورسات المجانية';

  CoursesState copyWith({
    CoursesStatus? status,
    List<CourseModel>? courses,
    CourseAccess? selectedAccess,
    bool? isRefreshing,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CoursesState(
      status: status ?? this.status,
      courses: courses ?? this.courses,
      selectedAccess: selectedAccess ?? this.selectedAccess,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    courses,
    selectedAccess,
    isRefreshing,
    errorMessage,
  ];
}
