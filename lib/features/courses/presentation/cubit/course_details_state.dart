import 'package:bta3_physia_admin/features/courses/data/models/course_draft.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:equatable/equatable.dart';

enum CourseStatus { loading, success, failure }

enum CourseSearchStatus {
  idle,
  loading,
  results,
  noResults,
  noStudents,
  failure,
}

class CourseDetailsState extends Equatable {
  const CourseDetailsState({
    this.courseStatus = CourseStatus.loading,
    this.selectedCourse,
    this.courseErrorMessage,
    this.isSaving = false,
    this.draft,
    this.isCreatingCourse = false,
    this.students = const <StudentModel>[],
    this.isStudentsLoading = false,
    this.studentsErrorMessage,
    this.searchQuery = '',
  });

  final CourseStatus courseStatus;
  final CourseModel? selectedCourse;
  final String? courseErrorMessage;
  final bool isSaving;

  final CourseDraft? draft;
  final bool isCreatingCourse;

  final List<StudentModel> students;
  final bool isStudentsLoading;
  final String? studentsErrorMessage;
  final String searchQuery;

  bool get hasQuery => searchQuery.trim().isNotEmpty;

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

  CourseDetailsState copyWith({
    CourseStatus? courseStatus,
    CourseModel? selectedCourse,
    bool clearSelectedCourse = false,
    String? courseErrorMessage,
    bool clearCourseError = false,
    bool? isSaving,
    CourseDraft? draft,
    bool clearDraft = false,
    bool? isCreatingCourse,
    List<StudentModel>? students,
    bool? isStudentsLoading,
    String? studentsErrorMessage,
    bool clearStudentsError = false,
    String? searchQuery,
  }) {
    return CourseDetailsState(
      courseStatus: courseStatus ?? this.courseStatus,
      selectedCourse: clearSelectedCourse
          ? null
          : (selectedCourse ?? this.selectedCourse),
      courseErrorMessage: clearCourseError
          ? null
          : (courseErrorMessage ?? this.courseErrorMessage),
      isSaving: isSaving ?? this.isSaving,
      draft: clearDraft ? null : (draft ?? this.draft),
      isCreatingCourse: isCreatingCourse ?? this.isCreatingCourse,
      students: students ?? this.students,
      isStudentsLoading: isStudentsLoading ?? this.isStudentsLoading,
      studentsErrorMessage: clearStudentsError
          ? null
          : (studentsErrorMessage ?? this.studentsErrorMessage),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    courseStatus,
    selectedCourse,
    courseErrorMessage,
    isSaving,
    draft,
    isCreatingCourse,
    students,
    isStudentsLoading,
    studentsErrorMessage,
    searchQuery,
  ];
}
