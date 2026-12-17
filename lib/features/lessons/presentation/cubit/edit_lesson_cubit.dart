import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/core/helper/app_validator.dart';
import 'package:bta3_physia_admin/features/lessons/domain/entities/lesson_entity.dart';
import 'package:bta3_physia_admin/features/lessons/domain/use_case/delete_lesson_use_case.dart';
import 'package:bta3_physia_admin/features/lessons/domain/use_case/get_lesson_by_id_use_case.dart';
import 'package:bta3_physia_admin/features/lessons/domain/use_case/update_lesson_use_case.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/edit_lesson_state.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EditLessonCubit extends Cubit<EditLessonState> {
  EditLessonCubit({
    required String lessonId,
    required GetLessonByIdUseCase getLessonByIdUseCase,
    required UpdateLessonUseCase updateLessonUseCase,
    required DeleteLessonUseCase deleteLessonUseCase,
  }) : _lessonId = lessonId.trim(),
       _getLessonByIdUseCase = getLessonByIdUseCase,
       _updateLessonUseCase = updateLessonUseCase,
       _deleteLessonUseCase = deleteLessonUseCase,
       super(const EditLessonState());

  final String _lessonId;

  final GetLessonByIdUseCase _getLessonByIdUseCase;
  final UpdateLessonUseCase _updateLessonUseCase;
  final DeleteLessonUseCase _deleteLessonUseCase;

  bool _isInitializing = false;

  Future<void> initialize() async {
    if (_isInitializing || isClosed || state.isPageReady) {
      return;
    }

    _isInitializing = true;

    try {
      if (isClosed) {
        return;
      }

      emit(const EditLessonState(pageStatus: EditLessonPageStatus.loading));

      final lessonResult = await _getLessonByIdUseCase(lessonId: _lessonId);

      _onLessonResult(lessonResult);
    } finally {
      _isInitializing = false;
    }
  }

  Future<void> retry() {
    return initialize();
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

  void selectReplacementPdf(EditLessonPdfFile file) {
    if (!_canEditForm) {
      return;
    }

    final normalizedName = file.name.trim();
    final normalizedPath = file.path.trim();

    final validationError = AppValidator.lessonPdfFile(
      fileName: normalizedName,
      extension: null,
      sizeInBytes: file.sizeInBytes,
      path: normalizedPath,
    );

    if (validationError != null) {
      return;
    }

    _updateForm((currentState) {
      return currentState.copyWith(
        replacementPdf: EditLessonPdfFile(
          name: normalizedName,
          path: normalizedPath,
          sizeInBytes: file.sizeInBytes,
        ),
        shouldRemoveExistingPdf: false,
      );
    });
  }

  void removeReplacementPdf() {
    _updateForm((currentState) {
      return currentState.copyWith(
        clearReplacementPdf: true,
        shouldRemoveExistingPdf: false,
      );
    });
  }

  void removeExistingPdf() {
    if (!_canEditForm || !state.hasExistingPdf) {
      return;
    }

    _updateForm((currentState) {
      return currentState.copyWith(
        clearReplacementPdf: true,
        shouldRemoveExistingPdf: true,
      );
    });
  }

  void _updateForm(
    EditLessonState Function(EditLessonState currentState) update,
  ) {
    if (!_canEditForm) {
      return;
    }

    final updatedState = update(state);

    emit(
      updatedState.copyWith(
        actionStatus: EditLessonActionStatus.idle,
        clearActionError: true,
      ),
    );
  }

  bool get _canEditForm {
    return !isClosed && state.isPageReady && !state.isActionInProgress;
  }

  Future<void> updateLesson() async {
    final currentState = state;

    if (!currentState.canUpdate) {
      return;
    }

    final currentLesson = currentState.lesson;

    if (currentLesson == null) {
      return;
    }

    final replacementPdf = currentState.replacementPdf;

    final shouldRemoveExistingPdf =
        currentState.shouldRemoveExistingPdf && replacementPdf == null;

    final normalizedYoutubeUrl = currentState.youtubeUrl.trim();

    final updatedLesson = LessonEntity(
      lessonId: currentLesson.lessonId,
      courseId: currentLesson.courseId,
      title: currentState.title.trim(),
      subtitle: currentState.subtitle.trim(),
      youtubeUrl: normalizedYoutubeUrl.isEmpty ? null : normalizedYoutubeUrl,
      pdfStoragePath: shouldRemoveExistingPdf
          ? null
          : currentLesson.pdfStoragePath,
      pdfFileName: shouldRemoveExistingPdf
          ? null
          : replacementPdf?.name ?? currentLesson.pdfFileName,
      pdfFileSize: shouldRemoveExistingPdf
          ? null
          : replacementPdf?.sizeInBytes ?? currentLesson.pdfFileSize,
      isPublished: currentState.isPublished,
    );

    emit(
      currentState.copyWith(
        actionStatus: EditLessonActionStatus.updating,
        clearActionError: true,
      ),
    );

    final result = await _updateLessonUseCase(
      lesson: updatedLesson,
      replacementPdfFilePath: replacementPdf?.path,
      removeExistingPdf: shouldRemoveExistingPdf,
    );

    if (isClosed) {
      return;
    }

    result.fold(_emitUpdateFailure, (_) => _emitUpdateSuccess(updatedLesson));
  }

  Future<void> deleteLesson() async {
    final currentState = state;

    if (!currentState.canDelete) {
      return;
    }

    final currentLesson = currentState.lesson;

    if (currentLesson == null) {
      return;
    }

    emit(
      currentState.copyWith(
        actionStatus: EditLessonActionStatus.deleting,
        clearActionError: true,
      ),
    );

    final result = await _deleteLessonUseCase(lessonId: currentLesson.lessonId);

    if (isClosed) {
      return;
    }

    result.fold(_emitDeleteFailure, (_) => _emitDeleteSuccess());
  }

  void consumeActionResult() {
    if (isClosed || state.isActionInProgress || state.isActionIdle) {
      return;
    }

    emit(
      state.copyWith(
        actionStatus: EditLessonActionStatus.idle,
        clearActionError: true,
      ),
    );
  }

  void _emitUpdateFailure(AppErrorModel error) {
    if (isClosed) {
      return;
    }

    emit(
      state.copyWith(
        actionStatus: EditLessonActionStatus.updateFailure,
        actionError: error,
      ),
    );
  }

  void _emitUpdateSuccess(LessonEntity updatedLesson) {
    if (isClosed) {
      return;
    }

    emit(
      state.copyWith(
        actionStatus: EditLessonActionStatus.updateSuccess,
        lesson: updatedLesson,
        clearReplacementPdf: true,
        shouldRemoveExistingPdf: false,
        clearActionError: true,
      ),
    );
  }

  void _emitDeleteFailure(AppErrorModel error) {
    if (isClosed) {
      return;
    }

    emit(
      state.copyWith(
        actionStatus: EditLessonActionStatus.deleteFailure,
        actionError: error,
      ),
    );
  }

  void _emitDeleteSuccess() {
    if (isClosed) {
      return;
    }

    emit(
      state.copyWith(
        actionStatus: EditLessonActionStatus.deleteSuccess,
        clearActionError: true,
      ),
    );
  }

  void _onLessonResult(Either<AppErrorModel, LessonEntity> result) {
    if (isClosed) {
      return;
    }

    result.fold(_emitPageFailure, (lesson) {
      emit(
        EditLessonState(
          pageStatus: EditLessonPageStatus.ready,
          actionStatus: EditLessonActionStatus.idle,
          lesson: lesson,
          title: lesson.title,
          subtitle: lesson.subtitle,
          youtubeUrl: lesson.youtubeUrl ?? '',
          isPublished: lesson.isPublished,
          shouldRemoveExistingPdf: false,
        ),
      );
    });
  }

  void _emitPageFailure(AppErrorModel error) {
    if (isClosed || state.hasPageFailure) {
      return;
    }

    emit(
      EditLessonState(
        pageStatus: EditLessonPageStatus.failure,
        pageError: error,
      ),
    );
  }
}
