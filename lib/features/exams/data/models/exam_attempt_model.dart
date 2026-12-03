import 'package:bta3_physia_admin/core/helper/app_date_time_formatter.dart';
import 'package:bta3_physia_admin/core/helper/arabic_numbers_helper.dart';
import 'package:equatable/equatable.dart';

enum ExamAttemptStatus { running, completed }

class ExamAttemptModel extends Equatable {
  const ExamAttemptModel({
    required this.id,
    required this.examId,
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    required this.startedAt,
    this.status = ExamAttemptStatus.running,
    this.submittedAt,
    this.score,
  });

  final String id;
  final String examId;
  final String studentId;
  final String studentName;
  final String studentEmail;
  final DateTime startedAt;
  final ExamAttemptStatus status;
  final DateTime? submittedAt;
  final int? score;

  bool get isRunning => status == ExamAttemptStatus.running;

  bool get isCompleted => status == ExamAttemptStatus.completed;

  String get listStatusLabel => isRunning
      ? 'محاولة جارية · لم يتم التسليم'
      : 'تم التسليم · اكتمل التصحيح';

  String get detailsStatusTitle =>
      isRunning ? 'المحاولة جارية' : 'تم التسليم والتصحيح';

  String get detailsStatusMessage => isRunning
      ? 'لم يسلم الطالب الإجابات بعد. قفل استقبال محاولات جديدة لا ينهي هذه المحاولة.'
      : 'اكتمل التصحيح. يمكنك مراجعة سجل نتائج الطالب.';

  String? get submittedDateLabel => submittedAt == null
      ? null
      : AppDateTimeFormatter.formatDate(submittedAt!);

  String? scoreLabel(int totalScore) {
    final int? value = score;

    if (value == null) return null;

    return '${toArabicNumbers(value)} / ${toArabicNumbers(totalScore)}';
  }

  ExamAttemptModel copyWith({
    ExamAttemptStatus? status,
    DateTime? submittedAt,
    int? score,
  }) {
    return ExamAttemptModel(
      id: id,
      examId: examId,
      studentId: studentId,
      studentName: studentName,
      studentEmail: studentEmail,
      startedAt: startedAt,
      status: status ?? this.status,
      submittedAt: submittedAt ?? this.submittedAt,
      score: score ?? this.score,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    examId,
    studentId,
    studentName,
    studentEmail,
    startedAt,
    status,
    submittedAt,
    score,
  ];
}
