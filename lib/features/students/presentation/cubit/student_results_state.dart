import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_result_entity.dart';
import 'package:equatable/equatable.dart';

enum StudentResultsStatus { loading, success, failure }

class StudentResultsState extends Equatable {
  const StudentResultsState({
    this.status = StudentResultsStatus.loading,
    this.student,
    this.results = const <StudentResultEntity>[],
    this.errorMessage,
  });

  final StudentResultsStatus status;
  final StudentEntity? student;
  final List<StudentResultEntity> results;
  final String? errorMessage;

  StudentResultsState copyWith({
    StudentResultsStatus? status,
    StudentEntity? student,
    List<StudentResultEntity>? results,
    String? errorMessage,
    bool clearError = false,
  }) {
    return StudentResultsState(
      status: status ?? this.status,
      student: student ?? this.student,
      results: results ?? this.results,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, student, results, errorMessage];
}
