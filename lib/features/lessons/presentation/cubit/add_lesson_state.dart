import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/core/helper/app_validator.dart';

enum AddLessonPageStatus { initial, loading, ready, failure }

enum AddLessonSubmissionStatus { idle, loading, success, failure }

class AddLessonPdfFile {
  const AddLessonPdfFile({
    required this.name,
    required this.path,
    required this.sizeInBytes,
  });

  final String name;
  final String path;
  final int sizeInBytes;

  bool get isValid {
    return name.trim().isNotEmpty && path.trim().isNotEmpty && sizeInBytes > 0;
  }
}

class AddLessonState {
  const AddLessonState({
    this.pageStatus = AddLessonPageStatus.initial,
    this.submissionStatus = AddLessonSubmissionStatus.idle,
    this.title = '',
    this.subtitle = '',
    this.youtubeUrl = '',
    this.isPublished = false,
    this.selectedPdf,
    this.error,
  });

  final AddLessonPageStatus pageStatus;
  final AddLessonSubmissionStatus submissionStatus;

  final String title;
  final String subtitle;
  final String youtubeUrl;

  final bool isPublished;

  final AddLessonPdfFile? selectedPdf;
  final AppErrorModel? error;

  bool get isPageLoading {
    return pageStatus == AddLessonPageStatus.initial ||
        pageStatus == AddLessonPageStatus.loading;
  }

  bool get isPageReady {
    return pageStatus == AddLessonPageStatus.ready;
  }

  bool get hasPageFailure {
    return pageStatus == AddLessonPageStatus.failure;
  }

  bool get isSubmitting {
    return submissionStatus == AddLessonSubmissionStatus.loading;
  }

  bool get submissionSucceeded {
    return submissionStatus == AddLessonSubmissionStatus.success;
  }

  bool get submissionFailed {
    return submissionStatus == AddLessonSubmissionStatus.failure;
  }

  bool get hasTitle {
    return title.trim().isNotEmpty;
  }

  bool get hasSubtitle {
    return subtitle.trim().isNotEmpty;
  }

  bool get hasYoutubeUrl {
    return youtubeUrl.trim().isNotEmpty;
  }

  bool get hasSelectedPdf {
    return selectedPdf != null;
  }

  bool get hasValidTitle {
    return AppValidator.lessonTitle(title) == null;
  }

  bool get hasValidSubtitle {
    return AppValidator.lessonSubtitle(subtitle) == null;
  }

  bool get hasValidYoutubeUrl {
    return AppValidator.youtubeUrl(youtubeUrl) == null;
  }

  bool get hasValidPdf {
    if (selectedPdf == null) {
      return true;
    }

    return selectedPdf!.isValid && AppValidator.lessonPdf(selectedPdf) == null;
  }

  bool get canSubmit {
    return isPageReady &&
        hasValidTitle &&
        hasValidSubtitle &&
        hasValidYoutubeUrl &&
        hasValidPdf &&
        !isSubmitting;
  }

  AddLessonState copyWith({
    AddLessonPageStatus? pageStatus,
    AddLessonSubmissionStatus? submissionStatus,
    String? title,
    String? subtitle,
    String? youtubeUrl,
    bool? isPublished,
    AddLessonPdfFile? selectedPdf,
    bool clearSelectedPdf = false,
    AppErrorModel? error,
    bool clearError = false,
  }) {
    return AddLessonState(
      pageStatus: pageStatus ?? this.pageStatus,
      submissionStatus: submissionStatus ?? this.submissionStatus,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      youtubeUrl: youtubeUrl ?? this.youtubeUrl,
      isPublished: isPublished ?? this.isPublished,
      selectedPdf: clearSelectedPdf ? null : selectedPdf ?? this.selectedPdf,
      error: clearError ? null : error ?? this.error,
    );
  }
}
