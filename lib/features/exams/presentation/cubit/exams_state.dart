import 'package:bta3_physia_admin/features/exams/data/models/exam_model.dart';
import 'package:equatable/equatable.dart';

enum ExamsStatus { loading, success, empty, failure }

class ExamsState extends Equatable {
  const ExamsState({
    this.status = ExamsStatus.loading,
    this.exams = const <ExamModel>[],
    this.errorMessage,
  });

  final ExamsStatus status;
  final List<ExamModel> exams;
  final String? errorMessage;

  bool get isLoading => status == ExamsStatus.loading;

  bool get isEmpty => status == ExamsStatus.empty;

  bool get hasExams => exams.isNotEmpty;

  int get examsCount => exams.length;

  ExamsState copyWith({
    ExamsStatus? status,
    List<ExamModel>? exams,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ExamsState(
      status: status ?? this.status,
      exams: exams ?? this.exams,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, exams, errorMessage];
}
