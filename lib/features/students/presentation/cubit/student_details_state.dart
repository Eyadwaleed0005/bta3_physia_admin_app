import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:equatable/equatable.dart';

enum StudentDetailsStatus { loading, success, failure }

enum StudentDeleteOutcome { deleted, failure }

class StudentDetailsState extends Equatable {
  const StudentDetailsState({
    this.status = StudentDetailsStatus.loading,
    this.student,
    this.availableGrades = const <GradeEntity>[],
    this.isSavingStudent = false,
    this.isDeletingStudent = false,
    this.errorMessage,
  });

  final StudentDetailsStatus status;
  final StudentEntity? student;

  final List<GradeEntity> availableGrades;

  final bool isSavingStudent;
  final bool isDeletingStudent;

  final String? errorMessage;

  String gradeNameOf(String gradeId) {
    final String normalizedGradeId = gradeId.trim();

    for (final GradeEntity grade in availableGrades) {
      if (grade.gradeId == normalizedGradeId) {
        return grade.name;
      }
    }

    return 'الصف الدراسي';
  }

  String get studentGradeLabel => gradeNameOf(student?.gradeId ?? '');
  bool get isLoading => isSavingStudent || isDeletingStudent;

  StudentDetailsState copyWith({
    StudentDetailsStatus? status,
    StudentEntity? student,
    List<GradeEntity>? availableGrades,
    bool? isSavingStudent,
    bool? isDeletingStudent,
    String? errorMessage,
    bool clearError = false,
  }) {
    return StudentDetailsState(
      status: status ?? this.status,
      student: student ?? this.student,
      availableGrades: availableGrades ?? this.availableGrades,
      isSavingStudent: isSavingStudent ?? this.isSavingStudent,
      isDeletingStudent: isDeletingStudent ?? this.isDeletingStudent,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    student,
    availableGrades,
    isSavingStudent,
    isDeletingStudent,
    errorMessage,
  ];
}
