import 'package:bta3_physia_admin/features/lessons_quiz/data/models/lesson_quiz_model.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/lesson_quiz_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LessonQuizCubit extends Cubit<LessonQuizState> {
  LessonQuizCubit()
    : super(
        LessonQuizState(
          exam: LessonQuizModel(id: _newExamId(), title: ''),
        ),
      );

  void begin({
    required LessonQuizModel? exam,
    required String courseId,
    String? lessonId,
  }) {
    if (isClosed) return;

    emit(
      LessonQuizState(
        exam: exam ?? LessonQuizModel(id: _newExamId(), title: ''),
        courseId: courseId,
        lessonId: lessonId,
      ),
    );
  }

  void updateTitle(String title) {
    if (isClosed) return;

    emit(state.copyWith(exam: state.exam.copyWith(title: title)));
  }

  void upsertQuestion(LessonQuizQuestionModel question) {
    if (isClosed) return;

    emit(state.copyWith(exam: state.exam.upsertQuestion(question)));
  }

  void deleteQuestion(String questionId) {
    if (isClosed) return;

    emit(state.copyWith(exam: state.exam.removeQuestion(questionId)));
  }

  Future<LessonQuizSaveOutcome> saveExam() async {
    if (isClosed || state.isSaving) return LessonQuizSaveOutcome.failure;

    if (!state.exam.isValid) return LessonQuizSaveOutcome.invalid;

    return LessonQuizSaveOutcome.saved;
  }

  Future<LessonQuizSaveOutcome> removeExam() async {
    if (isClosed || state.isSaving) return LessonQuizSaveOutcome.failure;

    emit(
      state.copyWith(
        exam: LessonQuizModel(id: _newExamId(), title: ''),
        clearError: true,
      ),
    );

    return LessonQuizSaveOutcome.deleted;
  }

  static String _newExamId() {
    return 'exam_${DateTime.now().microsecondsSinceEpoch}';
  }
}
