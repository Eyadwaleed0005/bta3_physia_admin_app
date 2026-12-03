import 'package:bta3_physia_admin/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia_admin/features/grades/data/models/dummy_grades_data.dart';
import 'package:equatable/equatable.dart';

enum ExamStatus { unpublished, published }

class ExamQuestionModel extends Equatable {
  const ExamQuestionModel({
    required this.id,
    required this.options,
    this.text = '',
    this.imagePath = '',
    this.correctIndex = -1,
    this.score = 1,
  });

  static const List<String> optionLabels = <String>['أ', 'ب', 'ج', 'د'];

  final String id;
  final String text;
  final String imagePath;
  final List<String> options;
  final int correctIndex;
  final int score;

  bool get hasImage => imagePath.trim().isNotEmpty;

  bool get hasText => text.trim().isNotEmpty;

  bool get hasTextOrImage =>
      text.trim().isNotEmpty || imagePath.trim().isNotEmpty;

  bool get hasCorrectAnswer =>
      correctIndex >= 0 && correctIndex < options.length;

  bool get hasCompleteOptions =>
      options.length == optionLabels.length &&
      options.every((String option) => option.trim().isNotEmpty);

  bool get hasValidScore => score > 0;

  bool get isValid =>
      hasText && hasCompleteOptions && hasCorrectAnswer && hasValidScore;

  String get correctAnswerLabel =>
      hasCorrectAnswer ? optionLabels[correctIndex] : '';

  String get scoreLabel => 'درجة ${toArabicNumbers(score)}';

  ExamQuestionModel copyWith({
    String? text,
    String? imagePath,
    List<String>? options,
    int? correctIndex,
    int? score,
  }) {
    return ExamQuestionModel(
      id: id,
      text: text ?? this.text,
      imagePath: imagePath ?? this.imagePath,
      options: options ?? this.options,
      correctIndex: correctIndex ?? this.correctIndex,
      score: score ?? this.score,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    text,
    imagePath,
    options,
    correctIndex,
    score,
  ];
}

class ExamModel extends Equatable {
  const ExamModel({
    required this.id,
    required this.title,
    required this.gradeId,
    required this.durationMinutes,
    this.questions = const <ExamQuestionModel>[],
    this.status = ExamStatus.unpublished,
  });

  final String id;
  final String title;
  final String gradeId;
  final int durationMinutes;
  final List<ExamQuestionModel> questions;
  final ExamStatus status;

  static String countLabel(int count) {
    if (count == 0) return 'لا توجد أسئلة';
    if (count == 1) return 'سؤال واحد';
    if (count == 2) return 'سؤالان';

    return '${toArabicNumbers(count)} أسئلة';
  }

  bool get isPublished => status == ExamStatus.published;

  String get statusLabel => isPublished ? 'منشور' : 'غير منشور';

  String get gradeLabel => DummyGradesData.nameOf(gradeId);

  String get durationLabel => '${toArabicNumbers(durationMinutes)} دقيقة';

  bool get hasQuestions => questions.isNotEmpty;

  int get questionsCount => questions.length;

  int get totalScore =>
      questions.fold<int>(0, (int sum, ExamQuestionModel question) {
        return sum + question.score;
      });

  bool get canPublish =>
      title.trim().isNotEmpty &&
      gradeId.trim().isNotEmpty &&
      durationMinutes > 0 &&
      questions.isNotEmpty &&
      questions.every((ExamQuestionModel question) => question.isValid);

  String get questionsLabel => countLabel(questionsCount);

  ExamModel copyWith({
    String? title,
    String? gradeId,
    int? durationMinutes,
    List<ExamQuestionModel>? questions,
    ExamStatus? status,
  }) {
    return ExamModel(
      id: id,
      title: title ?? this.title,
      gradeId: gradeId ?? this.gradeId,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      questions: questions ?? this.questions,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    title,
    gradeId,
    durationMinutes,
    questions,
    status,
  ];
}
