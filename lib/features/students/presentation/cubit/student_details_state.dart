import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:equatable/equatable.dart';

import '../../data/models/student_model.dart';

enum StudentDetailsStatus { loading, success, failure }

enum StudentDeleteOutcome { deleted, hasRunningExamAttempt, failure }

class StudentDetailsState extends Equatable {
  const StudentDetailsState({
    this.status = StudentDetailsStatus.loading,
    this.student,
    this.availableGrades = const <GradeEntity>[],
    this.errorMessage,
  });

  final StudentDetailsStatus status;
  final StudentModel? student;

  final List<GradeEntity> availableGrades;
  final String? errorMessage;

  StudentDetailsState copyWith({
    StudentDetailsStatus? status,
    StudentModel? student,
    List<GradeEntity>? availableGrades,
    String? errorMessage,
    bool clearError = false,
  }) {
    return StudentDetailsState(
      status: status ?? this.status,
      student: student ?? this.student,
      availableGrades: availableGrades ?? this.availableGrades,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    student,
    availableGrades,
    errorMessage,
  ];
}
