import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_image_file.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/use_case/create_lesson_quiz_question_use_case.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/add_lesson_quiz_question_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddLessonQuizQuestionCubit extends Cubit<AddLessonQuizQuestionState> {
  AddLessonQuizQuestionCubit({
    required CreateLessonQuizQuestionUseCase createLessonQuizQuestionUseCase,
  }) : _createLessonQuizQuestionUseCase = createLessonQuizQuestionUseCase,
       super(const AddLessonQuizQuestionInitial());

  final CreateLessonQuizQuestionUseCase _createLessonQuizQuestionUseCase;

  bool get isSubmitting {
    return state is AddLessonQuizQuestionLoading;
  }

  Future<void> addQuestion({
    required String lessonId,
    required String questionText,
    required int degree,
    required List<String> choices,
    LessonQuizQuestionImageFile? image,
  }) async {
    if (isSubmitting) {
      return;
    }

    emit(const AddLessonQuizQuestionLoading());

    final result = await _createLessonQuizQuestionUseCase(
      lessonId: lessonId,
      questionText: questionText,
      degree: degree,
      choices: choices,
      image: image,
    );

    if (isClosed) {
      return;
    }

    result.fold(
      (error) {
        emit(AddLessonQuizQuestionFailure(error: error));
      },
      (_) {
        emit(const AddLessonQuizQuestionSuccess());
      },
    );
  }
}
