import 'package:bta3_physia_admin/features/exams/data/models/exam_model.dart';
import 'package:equatable/equatable.dart';

class ExamDraft extends Equatable {
  const ExamDraft({
    this.title = '',
    this.gradeId = '',
    this.durationText = '',
    this.questions = const <ExamQuestionModel>[],
    this.status = ExamStatus.unpublished,
  });

  factory ExamDraft.fromExam(ExamModel exam) {
    return ExamDraft(
      title: exam.title,
      gradeId: exam.gradeId,
      durationText: exam.durationMinutes.toString(),
      questions: exam.questions,
      status: exam.status,
    );
  }

  final String title;
  final String gradeId;
  final String durationText;
  final List<ExamQuestionModel> questions;
  final ExamStatus status;

  int get durationMinutes => int.tryParse(durationText.trim()) ?? 0;

  bool get isPublished => status == ExamStatus.published;

  bool get canPublish =>
      title.trim().isNotEmpty &&
      gradeId.trim().isNotEmpty &&
      durationMinutes > 0 &&
      questions.isNotEmpty &&
      questions.every((ExamQuestionModel question) => question.isValid);

  bool get hasQuestions => questions.isNotEmpty;

  int get questionsCount => questions.length;

  int get totalScore =>
      questions.fold<int>(0, (int sum, ExamQuestionModel question) {
        return sum + question.score;
      });

  ExamQuestionModel? questionById(String questionId) {
    for (final ExamQuestionModel question in questions) {
      if (question.id == questionId) return question;
    }

    return null;
  }

  ExamDraft copyWith({
    String? title,
    String? gradeId,
    String? durationText,
    List<ExamQuestionModel>? questions,
    ExamStatus? status,
  }) {
    return ExamDraft(
      title: title ?? this.title,
      gradeId: gradeId ?? this.gradeId,
      durationText: durationText ?? this.durationText,
      questions: questions ?? this.questions,
      status: status ?? this.status,
    );
  }

  ExamDraft upsertQuestion(ExamQuestionModel question) {
    final List<ExamQuestionModel> updated = <ExamQuestionModel>[...questions];
    final int index = updated.indexWhere(
      (ExamQuestionModel item) => item.id == question.id,
    );

    if (index == -1) {
      updated.add(question);
    } else {
      updated[index] = question;
    }

    return copyWith(questions: updated);
  }

  ExamDraft removeQuestion(String questionId) {
    return copyWith(
      questions: questions
          .where((ExamQuestionModel question) => question.id != questionId)
          .toList(growable: false),
    );
  }

  ExamModel toNewExam({required String id, required ExamStatus status}) {
    return ExamModel(
      id: id,
      title: title.trim(),
      gradeId: gradeId,
      durationMinutes: durationMinutes,
      questions: questions,
      status: status,
    );
  }

  ExamModel applyTo(ExamModel exam, {required ExamStatus status}) {
    return ExamModel(
      id: exam.id,
      title: title.trim(),
      gradeId: gradeId,
      durationMinutes: durationMinutes,
      questions: questions,
      status: status,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    title,
    gradeId,
    durationText,
    questions,
    status,
  ];
}
