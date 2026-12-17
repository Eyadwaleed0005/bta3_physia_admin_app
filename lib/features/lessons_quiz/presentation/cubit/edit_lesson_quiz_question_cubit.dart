import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_image_file.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/use_case/update_lesson_quiz_question_use_case.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/edit_lesson_quiz_question_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EditLessonQuizQuestionCubit extends Cubit<EditLessonQuizQuestionState> {
  EditLessonQuizQuestionCubit(this._updateLessonQuizQuestionUseCase)
    : super(const EditLessonQuizQuestionInitial());

  final UpdateLessonQuizQuestionUseCase _updateLessonQuizQuestionUseCase;

  Future<void> updateQuestion({
    required String lessonId,
    required String questionId,
    required String questionText,
    required int degree,
    required List<String> choices,
    LessonQuizQuestionImageFile? newImage,
    bool removeCurrentImage = false,
  }) async {
    if (state is EditLessonQuizQuestionLoading) {
      return;
    }

    emit(const EditLessonQuizQuestionLoading());

    final result = await _updateLessonQuizQuestionUseCase(
      lessonId: lessonId,
      questionId: questionId,
      questionText: questionText,
      degree: degree,
      choices: choices,
      newImage: newImage,
      removeCurrentImage: removeCurrentImage,
    );

    if (isClosed) {
      return;
    }

    result.fold(
      (error) {
        emit(EditLessonQuizQuestionFailure(error: error));
      },
      (_) {
        emit(const EditLessonQuizQuestionSuccess());
      },
    );
  }
}
