import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_entity.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_entity.dart';

enum LessonQuizPageStatus { initial, loading, success, failure }

enum LessonQuizActionStatus {
  idle,
  savingAnswers,
  deletingQuestion,
  success,
  failure,
}

enum LessonQuizActionType { none, saveAnswers, deleteQuestion }

class LessonQuizState {
  LessonQuizState({
    required this.pageStatus,
    required this.exam,
    required Map<String, int> selectedCorrectChoiceIndexes,
    required Map<String, int> persistedCorrectChoiceIndexes,
    this.actionStatus = LessonQuizActionStatus.idle,
    this.actionType = LessonQuizActionType.none,
    this.pageError,
    this.actionError,
    this.deletingQuestionId,
  }) : selectedCorrectChoiceIndexes = Map<String, int>.unmodifiable(
         selectedCorrectChoiceIndexes,
       ),
       persistedCorrectChoiceIndexes = Map<String, int>.unmodifiable(
         persistedCorrectChoiceIndexes,
       );

  factory LessonQuizState.initial({required String lessonId}) {
    return LessonQuizState(
      pageStatus: LessonQuizPageStatus.initial,
      exam: LessonQuizEntity.empty(lessonId: lessonId),
      selectedCorrectChoiceIndexes: const {},
      persistedCorrectChoiceIndexes: const {},
    );
  }

  final LessonQuizPageStatus pageStatus;
  final LessonQuizEntity exam;

  final Map<String, int> selectedCorrectChoiceIndexes;

  final Map<String, int> persistedCorrectChoiceIndexes;

  final LessonQuizActionStatus actionStatus;
  final LessonQuizActionType actionType;

  final AppErrorModel? pageError;
  final AppErrorModel? actionError;

  final String? deletingQuestionId;

  bool get isInitial {
    return pageStatus == LessonQuizPageStatus.initial;
  }

  bool get isPageLoading {
    return pageStatus == LessonQuizPageStatus.loading;
  }

  bool get isPageReady {
    return pageStatus == LessonQuizPageStatus.success;
  }

  bool get hasPageFailure {
    return pageStatus == LessonQuizPageStatus.failure;
  }

  bool get isSavingAnswers {
    return actionStatus == LessonQuizActionStatus.savingAnswers;
  }

  bool get isDeletingQuestion {
    return actionStatus == LessonQuizActionStatus.deletingQuestion;
  }

  bool get isActionInProgress {
    return isSavingAnswers || isDeletingQuestion;
  }

  bool get hasActionSuccess {
    return actionStatus == LessonQuizActionStatus.success;
  }

  bool get hasActionFailure {
    return actionStatus == LessonQuizActionStatus.failure;
  }

  bool get hasQuestions {
    return exam.questions.isNotEmpty;
  }

  int get totalDegrees {
    return exam.totalDegrees;
  }

  int get questionsCount {
    return exam.questionsCount;
  }

  int get countQuestionsWithoutAnswer {
    int count = 0;

    for (final question in exam.questions) {
      if (selectedChoiceIndexFor(question.questionId) == null) {
        count++;
      }
    }

    return count;
  }

  bool get allQuestionsHaveSelectedAnswers {
    if (exam.questions.isEmpty) {
      return false;
    }

    for (final question in exam.questions) {
      final selectedIndex = selectedCorrectChoiceIndexes[question.questionId];

      if (selectedIndex == null ||
          selectedIndex < 0 ||
          selectedIndex >= question.choices.length) {
        return false;
      }
    }

    return true;
  }

  bool get hasUnsavedChanges {
    return !_areMapsEqual(
      selectedCorrectChoiceIndexes,
      persistedCorrectChoiceIndexes,
    );
  }

  bool get canSaveAnswers {
    return isPageReady &&
        !isActionInProgress &&
        allQuestionsHaveSelectedAnswers &&
        hasUnsavedChanges;
  }

  int? selectedChoiceIndexFor(String questionId) {
    return selectedCorrectChoiceIndexes[questionId];
  }

  bool isQuestionDeleting(String questionId) {
    return isDeletingQuestion && deletingQuestionId == questionId;
  }

  LessonQuizQuestionEntity? questionById(String questionId) {
    for (final question in exam.questions) {
      if (question.questionId == questionId) {
        return question;
      }
    }

    return null;
  }

  LessonQuizState copyWith({
    LessonQuizPageStatus? pageStatus,
    LessonQuizEntity? exam,
    Map<String, int>? selectedCorrectChoiceIndexes,
    Map<String, int>? persistedCorrectChoiceIndexes,
    LessonQuizActionStatus? actionStatus,
    LessonQuizActionType? actionType,
    AppErrorModel? pageError,
    bool clearPageError = false,
    AppErrorModel? actionError,
    bool clearActionError = false,
    String? deletingQuestionId,
    bool clearDeletingQuestionId = false,
  }) {
    return LessonQuizState(
      pageStatus: pageStatus ?? this.pageStatus,
      exam: exam ?? this.exam,
      selectedCorrectChoiceIndexes:
          selectedCorrectChoiceIndexes ?? this.selectedCorrectChoiceIndexes,
      persistedCorrectChoiceIndexes:
          persistedCorrectChoiceIndexes ?? this.persistedCorrectChoiceIndexes,
      actionStatus: actionStatus ?? this.actionStatus,
      actionType: actionType ?? this.actionType,
      pageError: clearPageError ? null : pageError ?? this.pageError,
      actionError: clearActionError ? null : actionError ?? this.actionError,
      deletingQuestionId: clearDeletingQuestionId
          ? null
          : deletingQuestionId ?? this.deletingQuestionId,
    );
  }

  static bool _areMapsEqual(Map<String, int> first, Map<String, int> second) {
    if (first.length != second.length) {
      return false;
    }

    for (final entry in first.entries) {
      if (second[entry.key] != entry.value) {
        return false;
      }
    }

    return true;
  }
}
