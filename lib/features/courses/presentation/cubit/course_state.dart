import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:equatable/equatable.dart';

enum CourseListFilter { paid, free }

enum CoursesStatus { loading, success, empty, failure }

class CourseState extends Equatable {
  const CourseState({
    this.status = CoursesStatus.loading,
    this.courses = const <CourseEntity>[],
    this.grades = const <GradeEntity>[],
    this.selectedFilter = CourseListFilter.paid,
    this.isRefreshing = false,
    this.errorMessage,
  });

  final CoursesStatus status;
  final List<CourseEntity> courses;
  final List<GradeEntity> grades;
  final CourseListFilter selectedFilter;
  final bool isRefreshing;
  final String? errorMessage;

  bool get hasCourses => courses.isNotEmpty;

  List<CourseEntity> get visibleCourses {
    final bool showFree = selectedFilter == CourseListFilter.free;

    return courses
        .where((CourseEntity course) => course.isFree == showFree)
        .toList(growable: false);
  }

  String get sectionTitle => selectedFilter == CourseListFilter.paid
      ? 'الكورسات المدفوعة'
      : 'الكورسات المجانية';

  String gradeLabelOf(String gradeId) {
    final String normalizedGradeId = gradeId.trim();

    for (final GradeEntity grade in grades) {
      if (grade.gradeId == normalizedGradeId) {
        return grade.name;
      }
    }

    return 'الصف الدراسي';
  }

  CourseState copyWith({
    CoursesStatus? status,
    List<CourseEntity>? courses,
    List<GradeEntity>? grades,
    CourseListFilter? selectedFilter,
    bool? isRefreshing,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CourseState(
      status: status ?? this.status,
      courses: courses ?? this.courses,
      grades: grades ?? this.grades,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    courses,
    grades,
    selectedFilter,
    isRefreshing,
    errorMessage,
  ];
}
