import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/lessons/domain/entities/lesson_entity.dart';
import 'package:bta3_physia_admin/features/lessons/domain/use_case/create_lesson_use_case.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/add_lesson_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddLessonCubit extends Cubit<AddLessonState> {
  AddLessonCubit({
    required String courseId,
    required CreateLessonUseCase createLessonUseCase,
  }) : _courseId = courseId.trim(),
       _createLessonUseCase = createLessonUseCase,
       super(const AddLessonState());

  final String _courseId;
  final CreateLessonUseCase _createLessonUseCase;

  void load() {
    if (isClosed || state.isPageReady) {
      return;
    }

    emit(state.copyWith(pageStatus: AddLessonPageStatus.ready));
  }

  void changeTitle(String value) {
    _updateForm((currentState) {
      return currentState.copyWith(title: value);
    });
  }

  void changeSubtitle(String value) {
    _updateForm((currentState) {
      return currentState.copyWith(subtitle: value);
    });
  }

  void changeYoutubeUrl(String value) {
    _updateForm((currentState) {
      return currentState.copyWith(youtubeUrl: value);
    });
  }

  void changePublicationStatus(bool isPublished) {
    _updateForm((currentState) {
      return currentState.copyWith(isPublished: isPublished);
    });
  }

  void selectPdf(AddLessonPdfFile pdfFile) {
    _updateForm((currentState) {
      return currentState.copyWith(selectedPdf: pdfFile);
    });
  }

  void removePdf() {
    _updateForm((currentState) {
      return currentState.copyWith(clearSelectedPdf: true);
    });
  }

  void _updateForm(
    AddLessonState Function(AddLessonState currentState) update,
  ) {
    if (isClosed || state.isSubmitting) {
      return;
    }

    final updatedState = update(state);

    emit(
      updatedState.copyWith(
        submissionStatus: AddLessonSubmissionStatus.idle,
        clearError: true,
      ),
    );
  }

  Future<void> createLesson() async {
    final currentState = state;

    if (!currentState.canSubmit) {
      return;
    }

    final selectedPdf = currentState.selectedPdf;

    emit(
      currentState.copyWith(
        submissionStatus: AddLessonSubmissionStatus.loading,
        clearError: true,
      ),
    );

    final normalizedYoutubeUrl = currentState.youtubeUrl.trim();

    final lesson = LessonEntity(
      lessonId: _generateLessonId(),
      courseId: _courseId,
      title: currentState.title.trim(),
      subtitle: currentState.subtitle.trim(),
      youtubeUrl: normalizedYoutubeUrl.isEmpty ? null : normalizedYoutubeUrl,
      pdfFileName: selectedPdf?.name.trim(),
      pdfFileSize: selectedPdf?.sizeInBytes,
      pdfStoragePath: null,
      isPublished: currentState.isPublished,
    );

    final result = await _createLessonUseCase(
      lesson: lesson,
      localPdfFilePath: selectedPdf?.path.trim(),
    );

    if (isClosed) {
      return;
    }

    result.fold(_emitSubmissionFailure, (_) => _emitSubmissionSuccess());
  }

  void consumeSubmissionResult() {
    if (isClosed || state.submissionStatus == AddLessonSubmissionStatus.idle) {
      return;
    }

    emit(
      state.copyWith(
        submissionStatus: AddLessonSubmissionStatus.idle,
        clearError: true,
      ),
    );
  }

  void _emitSubmissionFailure(AppErrorModel error) {
    if (isClosed) {
      return;
    }

    emit(
      state.copyWith(
        submissionStatus: AddLessonSubmissionStatus.failure,
        error: error,
      ),
    );
  }

  void _emitSubmissionSuccess() {
    if (isClosed) {
      return;
    }

    emit(
      state.copyWith(
        submissionStatus: AddLessonSubmissionStatus.success,
        clearError: true,
      ),
    );
  }

  String _generateLessonId() {
    final timestamp = DateTime.now().toUtc().microsecondsSinceEpoch;

    return 'lesson_$timestamp';
  }
}
