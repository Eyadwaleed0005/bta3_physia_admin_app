import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';

sealed class EditLessonQuizQuestionState {
  const EditLessonQuizQuestionState();
}

final class EditLessonQuizQuestionInitial extends EditLessonQuizQuestionState {
  const EditLessonQuizQuestionInitial();
}

final class EditLessonQuizQuestionLoading extends EditLessonQuizQuestionState {
  const EditLessonQuizQuestionLoading();
}

final class EditLessonQuizQuestionSuccess extends EditLessonQuizQuestionState {
  const EditLessonQuizQuestionSuccess();
}

final class EditLessonQuizQuestionFailure extends EditLessonQuizQuestionState {
  const EditLessonQuizQuestionFailure({required this.error});

  final AppErrorModel error;
}
