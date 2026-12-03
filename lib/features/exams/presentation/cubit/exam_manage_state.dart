import 'package:bta3_physia_admin/features/exams/data/models/exam_attempt_model.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_model.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:equatable/equatable.dart';

enum ExamViewStatus { loading, success, failure }

enum ExamPublishOutcome { updated, invalidContent, failure }

enum ExamDeleteOutcome { deleted, blockedByRunningAttempt, failure }

class ExamManageState extends Equatable {
  const ExamManageState({
    this.status = ExamViewStatus.loading,
    this.exam,
    this.attempts = const <ExamAttemptModel>[],
    this.attemptStudent,
    this.isBusy = false,
    this.errorMessage,
  });

  final ExamViewStatus status;
  final ExamModel? exam;
  final List<ExamAttemptModel> attempts;

  /// Latest profile snapshot of the student shown on the attempt-details
  /// screen. Kept outside [attempts] so profile-only changes do not rebuild
  /// the whole attempt list.
  final StudentModel? attemptStudent;
  final bool isBusy;
  final String? errorMessage;

  bool get isPublished => exam?.isPublished ?? false;

  bool get hasAttempts => attempts.isNotEmpty;

  bool get hasRunningAttempt =>
      attempts.any((ExamAttemptModel attempt) => attempt.isRunning);

  int get runningAttemptsCount =>
      attempts.where((ExamAttemptModel attempt) => attempt.isRunning).length;

  int get completedAttemptsCount =>
      attempts.where((ExamAttemptModel attempt) => attempt.isCompleted).length;

  /// Editing is locked once any attempt has started.
  bool get canEdit => exam != null && !hasAttempts;

  /// Deleting is locked only while an attempt is still running.
  bool get canDelete => exam != null && !hasRunningAttempt;

  int get totalScore => exam?.totalScore ?? 0;

  ExamAttemptModel? attemptById(String attemptId) {
    for (final ExamAttemptModel attempt in attempts) {
      if (attempt.id == attemptId) return attempt;
    }

    return null;
  }

  ExamManageState copyWith({
    ExamViewStatus? status,
    ExamModel? exam,
    List<ExamAttemptModel>? attempts,
    StudentModel? attemptStudent,
    bool clearAttemptStudent = false,
    bool? isBusy,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ExamManageState(
      status: status ?? this.status,
      exam: exam ?? this.exam,
      attempts: attempts ?? this.attempts,
      attemptStudent: clearAttemptStudent
          ? null
          : (attemptStudent ?? this.attemptStudent),
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    exam,
    attempts,
    attemptStudent,
    isBusy,
    errorMessage,
  ];
}
