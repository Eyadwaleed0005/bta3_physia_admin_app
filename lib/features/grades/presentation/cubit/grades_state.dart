import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:equatable/equatable.dart';

enum GradesStatus { loading, success, empty, failure }

class GradesState extends Equatable {
  const GradesState({
    this.status = GradesStatus.loading,
    this.grades = const <GradeEntity>[],
    this.isRefreshing = false,
    this.errorMessage,
  });

  final GradesStatus status;
  final List<GradeEntity> grades;
  final bool isRefreshing;
  final String? errorMessage;

  bool get hasGrades => grades.isNotEmpty;

  GradeEntity? gradeById(String gradeId) {
    for (final GradeEntity grade in grades) {
      if (grade.gradeId == gradeId) return grade;
    }

    return null;
  }

  GradesState copyWith({
    GradesStatus? status,
    List<GradeEntity>? grades,
    bool? isRefreshing,
    String? errorMessage,
    bool clearError = false,
  }) {
    return GradesState(
      status: status ?? this.status,
      grades: grades ?? this.grades,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    grades,
    isRefreshing,
    errorMessage,
  ];
}
