import 'dart:async';

import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_entity.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_entity.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/use_case/delete_lesson_quiz_question_use_case.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/use_case/save_lesson_quiz_answers_use_case.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/use_case/stream_lesson_quiz_use_case.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/lesson_quiz_state.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LessonQuizCubit extends Cubit<LessonQuizState> {
  LessonQuizCubit({
    required String lessonId,
    required StreamLessonQuizUseCase streamLessonQuizUseCase,
    required DeleteLessonQuizQuestionUseCase deleteLessonQuizQuestionUseCase,
    required SaveLessonQuizAnswersUseCase saveLessonQuizAnswersUseCase,
  }) : _lessonId = lessonId.trim(),
       _streamLessonQuizUseCase = streamLessonQuizUseCase,
       _deleteLessonQuizQuestionUseCase = deleteLessonQuizQuestionUseCase,
       _saveLessonQuizAnswersUseCase = saveLessonQuizAnswersUseCase,
       super(LessonQuizState.initial(lessonId: lessonId.trim()));

  final String _lessonId;

  final StreamLessonQuizUseCase _streamLessonQuizUseCase;
  final DeleteLessonQuizQuestionUseCase _deleteLessonQuizQuestionUseCase;
  final SaveLessonQuizAnswersUseCase _saveLessonQuizAnswersUseCase;

  StreamSubscription<Either<AppErrorModel, LessonQuizEntity>>?
  _examSubscription;

  Future<void> initialize() async {
    await _startWatchingExam();
  }

  Future<void> retry() async {
    if (state.isPageLoading) {
      return;
    }

    await _startWatchingExam();
  }

  void selectCorrectChoice({
    required String questionId,
    required int choiceIndex,
  }) {
    if (!state.isPageReady || state.isActionInProgress) {
      return;
    }

    final normalizedQuestionId = questionId.trim();

    final question = state.questionById(normalizedQuestionId);

    if (question == null ||
        choiceIndex < 0 ||
        choiceIndex >= question.choices.length) {
      return;
    }

    final updatedSelections = Map<String, int>.from(
      state.selectedCorrectChoiceIndexes,
    );

    updatedSelections[normalizedQuestionId] = choiceIndex;

    emit(
      state.copyWith(
        selectedCorrectChoiceIndexes: updatedSelections,
        actionStatus: LessonQuizActionStatus.idle,
        actionType: LessonQuizActionType.none,
        clearActionError: true,
        clearDeletingQuestionId: true,
      ),
    );
  }

  Future<void> saveAnswers() async {
    if (!state.canSaveAnswers) {
      return;
    }

    emit(
      state.copyWith(
        actionStatus: LessonQuizActionStatus.savingAnswers,
        actionType: LessonQuizActionType.saveAnswers,
        clearActionError: true,
        clearDeletingQuestionId: true,
      ),
    );

    final answers = Map<String, int>.unmodifiable(
      state.selectedCorrectChoiceIndexes,
    );

    final result = await _saveLessonQuizAnswersUseCase(
      lessonId: _lessonId,
      correctChoiceIndexes: answers,
    );

    if (isClosed) {
      return;
    }

    result.fold(
      (error) {
        emit(
          state.copyWith(
            actionStatus: LessonQuizActionStatus.failure,
            actionType: LessonQuizActionType.saveAnswers,
            actionError: error,
            clearDeletingQuestionId: true,
          ),
        );
      },
      (_) {
        emit(
          state.copyWith(
            persistedCorrectChoiceIndexes: answers,
            actionStatus: LessonQuizActionStatus.success,
            actionType: LessonQuizActionType.saveAnswers,
            clearActionError: true,
            clearDeletingQuestionId: true,
          ),
        );
      },
    );
  }

  Future<void> deleteQuestion({required String questionId}) async {
    if (!state.isPageReady || state.isActionInProgress) {
      return;
    }

    final normalizedQuestionId = questionId.trim();

    if (normalizedQuestionId.isEmpty) {
      return;
    }

    final question = state.questionById(normalizedQuestionId);

    if (question == null) {
      return;
    }

    emit(
      state.copyWith(
        actionStatus: LessonQuizActionStatus.deletingQuestion,
        actionType: LessonQuizActionType.deleteQuestion,
        deletingQuestionId: normalizedQuestionId,
        clearActionError: true,
      ),
    );

    final result = await _deleteLessonQuizQuestionUseCase(
      lessonId: _lessonId,
      questionId: normalizedQuestionId,
    );

    if (isClosed) {
      return;
    }

    result.fold(
      (error) {
        emit(
          state.copyWith(
            actionStatus: LessonQuizActionStatus.failure,
            actionType: LessonQuizActionType.deleteQuestion,
            actionError: error,
            clearDeletingQuestionId: true,
          ),
        );
      },
      (_) {
        _handleDeleteQuestionSuccess(normalizedQuestionId);
      },
    );
  }

  void clearActionFeedback() {
    if (state.isActionInProgress) {
      return;
    }

    emit(
      state.copyWith(
        actionStatus: LessonQuizActionStatus.idle,
        actionType: LessonQuizActionType.none,
        clearActionError: true,
        clearDeletingQuestionId: true,
      ),
    );
  }

  Future<void> _startWatchingExam() async {
    await _examSubscription?.cancel();
    _examSubscription = null;

    if (isClosed) {
      return;
    }

    emit(
      state.copyWith(
        pageStatus: LessonQuizPageStatus.loading,
        clearPageError: true,
      ),
    );

    _examSubscription = _streamLessonQuizUseCase(lessonId: _lessonId)
        .listen((result) {
          result.fold(_handleStreamFailure, _handleStreamSuccess);
        });
  }

  void _handleStreamFailure(AppErrorModel error) {
    if (isClosed) {
      return;
    }

    emit(
      state.copyWith(
        pageStatus: LessonQuizPageStatus.failure,
        pageError: error,
      ),
    );
  }

  void _handleStreamSuccess(LessonQuizEntity exam) {
    if (isClosed) {
      return;
    }

    final persistedAnswers = <String, int>{};
    final updatedSelections = <String, int>{};

    for (final question in exam.questions) {
      final questionId = question.questionId;
      final persistedIndex = question.correctChoiceIndex;

      if (_isValidChoiceIndex(
        question: question,
        choiceIndex: persistedIndex,
      )) {
        persistedAnswers[questionId] = persistedIndex!;
      }

      final localSelectedIndex = state.selectedCorrectChoiceIndexes[questionId];

      if (_isValidChoiceIndex(
        question: question,
        choiceIndex: localSelectedIndex,
      )) {
        updatedSelections[questionId] = localSelectedIndex!;
        continue;
      }

      if (_isValidChoiceIndex(
        question: question,
        choiceIndex: persistedIndex,
      )) {
        updatedSelections[questionId] = persistedIndex!;
      }
    }

    emit(
      state.copyWith(
        pageStatus: LessonQuizPageStatus.success,
        exam: exam,
        selectedCorrectChoiceIndexes: updatedSelections,
        persistedCorrectChoiceIndexes: persistedAnswers,
        clearPageError: true,
      ),
    );
  }

  void _handleDeleteQuestionSuccess(String questionId) {
    final updatedQuestions = state.exam.questions
        .where((question) => question.questionId != questionId)
        .toList(growable: false);

    final updatedSelections = Map<String, int>.from(
      state.selectedCorrectChoiceIndexes,
    )..remove(questionId);

    final updatedPersistedAnswers = Map<String, int>.from(
      state.persistedCorrectChoiceIndexes,
    )..remove(questionId);

    emit(
      state.copyWith(
        exam: state.exam.copyWith(
          questions: List<LessonQuizQuestionEntity>.unmodifiable(
            updatedQuestions,
          ),
        ),
        selectedCorrectChoiceIndexes: updatedSelections,
        persistedCorrectChoiceIndexes: updatedPersistedAnswers,
        actionStatus: LessonQuizActionStatus.success,
        actionType: LessonQuizActionType.deleteQuestion,
        clearActionError: true,
        clearDeletingQuestionId: true,
      ),
    );
  }

  bool _isValidChoiceIndex({
    required LessonQuizQuestionEntity question,
    required int? choiceIndex,
  }) {
    if (choiceIndex == null) {
      return false;
    }

    return choiceIndex >= 0 && choiceIndex < question.choices.length;
  }

  @override
  Future<void> close() async {
    await _examSubscription?.cancel();

    return super.close();
  }
}
