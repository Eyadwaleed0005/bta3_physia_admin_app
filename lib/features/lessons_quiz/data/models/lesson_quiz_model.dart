import 'package:bta3_physia_admin/core/helper/arabic_numbers_helper.dart';
import 'package:equatable/equatable.dart';

class LessonQuizQuestionModel extends Equatable {
  const LessonQuizQuestionModel({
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

  LessonQuizQuestionModel copyWith({
    String? text,
    String? imagePath,
    List<String>? options,
    int? correctIndex,
    int? score,
  }) {
    return LessonQuizQuestionModel(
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

class LessonQuizModel extends Equatable {
  const LessonQuizModel({
    required this.id,
    required this.title,
    this.questions = const <LessonQuizQuestionModel>[],
  });

  final String id;
  final String title;
  final List<LessonQuizQuestionModel> questions;

  static String countLabel(int count) {
    if (count == 0) return 'لا توجد أسئلة';
    if (count == 1) return 'سؤال واحد';
    if (count == 2) return 'سؤالان';

    return '${toArabicNumbers(count)} أسئلة';
  }

  bool get hasQuestions => questions.isNotEmpty;

  int get questionsCount => questions.length;

  int get totalScore =>
      questions.fold<int>(0, (int sum, LessonQuizQuestionModel question) {
        return sum + question.score;
      });

  bool get isValid =>
      title.trim().isNotEmpty &&
      questions.isNotEmpty &&
      questions.every((LessonQuizQuestionModel question) => question.isValid);

  LessonQuizQuestionModel? questionById(String questionId) {
    for (final LessonQuizQuestionModel question in questions) {
      if (question.id == questionId) return question;
    }

    return null;
  }

  LessonQuizModel copyWith({
    String? title,
    List<LessonQuizQuestionModel>? questions,
  }) {
    return LessonQuizModel(
      id: id,
      title: title ?? this.title,
      questions: questions ?? this.questions,
    );
  }

  LessonQuizModel upsertQuestion(LessonQuizQuestionModel question) {
    final List<LessonQuizQuestionModel> updated = <LessonQuizQuestionModel>[
      ...questions,
    ];
    final int index = updated.indexWhere(
      (LessonQuizQuestionModel item) => item.id == question.id,
    );

    if (index == -1) {
      updated.add(question);
    } else {
      updated[index] = question;
    }

    return copyWith(questions: updated);
  }

  LessonQuizModel removeQuestion(String questionId) {
    return copyWith(
      questions: questions
          .where(
            (LessonQuizQuestionModel question) => question.id != questionId,
          )
          .toList(growable: false),
    );
  }

  @override
  List<Object?> get props => <Object?>[id, title, questions];
}
