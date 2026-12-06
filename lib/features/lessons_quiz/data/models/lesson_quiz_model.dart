import 'package:bta3_physia_admin/core/helper/arabic_numbers_helper.dart';
import 'package:equatable/equatable.dart';

class LessonQuestionModel extends Equatable {
  const LessonQuestionModel({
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

  bool get hasTextOrImage =>
      text.trim().isNotEmpty || imagePath.trim().isNotEmpty;

  bool get hasCorrectAnswer =>
      correctIndex >= 0 && correctIndex < options.length;

  bool get hasCompleteOptions =>
      options.length == optionLabels.length &&
      options.every((String option) => option.trim().isNotEmpty);

  bool get isValid => hasTextOrImage && hasCompleteOptions && hasCorrectAnswer;

  String get correctAnswerLabel =>
      hasCorrectAnswer ? optionLabels[correctIndex] : '';

  LessonQuestionModel copyWith({
    String? text,
    String? imagePath,
    List<String>? options,
    int? correctIndex,
    int? score,
  }) {
    return LessonQuestionModel(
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

class LessonExamModel extends Equatable {
  const LessonExamModel({
    required this.id,
    required this.title,
    this.questions = const <LessonQuestionModel>[],
  });

  final String id;
  final String title;
  final List<LessonQuestionModel> questions;

  static String countLabel(int count) {
    if (count == 0) return 'لا توجد أسئلة';
    if (count == 1) return 'سؤال واحد';
    if (count == 2) return 'سؤالان';

    return '${toArabicNumbers(count)} أسئلة';
  }

  bool get hasQuestions => questions.isNotEmpty;

  int get questionsCount => questions.length;

  int get totalScore =>
      questions.fold<int>(0, (int sum, LessonQuestionModel question) {
        return sum + question.score;
      });

  bool get isValid =>
      title.trim().isNotEmpty &&
      questions.isNotEmpty &&
      questions.every((LessonQuestionModel question) => question.isValid);

  LessonQuestionModel? questionById(String questionId) {
    for (final LessonQuestionModel question in questions) {
      if (question.id == questionId) return question;
    }

    return null;
  }

  LessonExamModel copyWith({
    String? title,
    List<LessonQuestionModel>? questions,
  }) {
    return LessonExamModel(
      id: id,
      title: title ?? this.title,
      questions: questions ?? this.questions,
    );
  }

  LessonExamModel upsertQuestion(LessonQuestionModel question) {
    final List<LessonQuestionModel> updated = <LessonQuestionModel>[
      ...questions,
    ];
    final int index = updated.indexWhere(
      (LessonQuestionModel item) => item.id == question.id,
    );

    if (index == -1) {
      updated.add(question);
    } else {
      updated[index] = question;
    }

    return copyWith(questions: updated);
  }

  LessonExamModel removeQuestion(String questionId) {
    return copyWith(
      questions: questions
          .where((LessonQuestionModel question) => question.id != questionId)
          .toList(growable: false),
    );
  }

  @override
  List<Object?> get props => <Object?>[id, title, questions];
}
