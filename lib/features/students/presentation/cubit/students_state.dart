import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:equatable/equatable.dart';

enum StudentsStatus { loading, success, empty, failure }

class StudentsState extends Equatable {
  const StudentsState({
    this.status = StudentsStatus.loading,
    this.students = const <StudentEntity>[],
    this.availableGrades = const <GradeEntity>[],
    this.query = '',
    this.gradeFilter,
    this.isGradesLoading = false,
    this.gradesErrorMessage,
    this.visibleCount = pageSize,
    this.isRefreshing = false,
    this.errorMessage,
  });

  static const int pageSize = 4;

  final StudentsStatus status;
  final List<StudentEntity> students;

  final List<GradeEntity> availableGrades;
  final bool isGradesLoading;
  final String? gradesErrorMessage;
  final String query;
  final GradeEntity? gradeFilter;
  final int visibleCount;
  final bool isRefreshing;
  final String? errorMessage;

  bool get hasSearch => query.trim().isNotEmpty;

  bool get hasMore => filteredStudents.length > visibleCount;

  List<StudentEntity> get filteredStudents {
    final String normalizedQuery = query.trim().toLowerCase();

    return students
        .where((StudentEntity student) {
          final bool matchesGrade =
              gradeFilter == null || student.gradeId == gradeFilter!.gradeId;

          if (!matchesGrade) return false;

          if (normalizedQuery.isEmpty) return true;

          return student.name.toLowerCase().contains(normalizedQuery) ||
              student.email.toLowerCase().contains(normalizedQuery);
        })
        .toList(growable: false);
  }

  List<StudentEntity> get visibleStudents {
    final List<StudentEntity> filtered = filteredStudents;

    if (visibleCount >= filtered.length) return filtered;

    return filtered.sublist(0, visibleCount);
  }

  String get searchResultTitle {
    if (!hasSearch) return '';

    final String trimmedQuery = query.trim();

    return trimmedQuery.contains('@')
        ? 'نتيجة البحث: بالبريد'
        : 'نتيجة البحث: $trimmedQuery';
  }

  String get listTitle {
    if (hasSearch) return searchResultTitle;
    if (gradeFilter != null) return gradeFilter!.name;

    return 'قائمة الطلاب';
  }

  String gradeNameOf(String gradeId) {
    final String normalizedGradeId = gradeId.trim();

    for (final GradeEntity grade in availableGrades) {
      if (grade.gradeId == normalizedGradeId) {
        return grade.name;
      }
    }

    return 'الصف الدراسي';
  }

  StudentsState copyWith({
    StudentsStatus? status,
    List<StudentEntity>? students,
    List<GradeEntity>? availableGrades,
    String? query,
    GradeEntity? gradeFilter,
    bool clearGradeFilter = false,
    int? visibleCount,
    bool? isRefreshing,
    String? errorMessage,
    bool clearError = false,
    bool? isGradesLoading,
    String? gradesErrorMessage,
    bool clearGradesError = false,
  }) {
    return StudentsState(
      status: status ?? this.status,
      students: students ?? this.students,
      availableGrades: availableGrades ?? this.availableGrades,
      query: query ?? this.query,
      gradeFilter: clearGradeFilter ? null : (gradeFilter ?? this.gradeFilter),
      visibleCount: visibleCount ?? this.visibleCount,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isGradesLoading: isGradesLoading ?? this.isGradesLoading,
      gradesErrorMessage: clearGradesError
          ? null
          : (gradesErrorMessage ?? this.gradesErrorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    students,
    availableGrades,
    query,
    gradeFilter,
    visibleCount,
    isRefreshing,
    errorMessage,
    isGradesLoading,
    gradesErrorMessage,
  ];
}
