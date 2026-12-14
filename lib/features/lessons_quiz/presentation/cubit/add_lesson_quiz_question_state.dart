import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';

sealed class AddLessonQuizQuestionState {
  const AddLessonQuizQuestionState();
}

final class AddLessonQuizQuestionInitial extends AddLessonQuizQuestionState {
  const AddLessonQuizQuestionInitial();
}

final class AddLessonQuizQuestionLoading extends AddLessonQuizQuestionState {
  const AddLessonQuizQuestionLoading();
}

final class AddLessonQuizQuestionSuccess extends AddLessonQuizQuestionState {
  const AddLessonQuizQuestionSuccess();
}

final class AddLessonQuizQuestionFailure extends AddLessonQuizQuestionState {
  const AddLessonQuizQuestionFailure({required this.error});

  final AppErrorModel error;
}
