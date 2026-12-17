import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_image_file.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:equatable/equatable.dart';

enum AddCoursePageStatus { initial, loading, ready, failure }

enum AddCourseSubmissionStatus { idle, loading, success, failure }

class AddCourseState extends Equatable {
  const AddCourseState({
    this.pageStatus = AddCoursePageStatus.initial,
    this.submissionStatus = AddCourseSubmissionStatus.idle,
    this.grades = const <GradeEntity>[],
    this.name = '',
    this.description = '',
    this.gradeId = '',
    this.isFree = false,
    this.isPublished = false,
    this.selectedCover,
    this.coverPreviewPath,
    this.pageError,
    this.submissionError,
  });

  final AddCoursePageStatus pageStatus;
  final AddCourseSubmissionStatus submissionStatus;
  final List<GradeEntity> grades;

  final String name;
  final String description;
  final String gradeId;
  final bool isFree;
  final bool isPublished;

  final CourseImageFile? selectedCover;
  final String? coverPreviewPath;

  final AppErrorModel? pageError;
  final AppErrorModel? submissionError;

  bool get isPageLoading {
    return pageStatus == AddCoursePageStatus.initial ||
        pageStatus == AddCoursePageStatus.loading;
  }

  bool get isPageReady => pageStatus == AddCoursePageStatus.ready;

  bool get hasPageFailure => pageStatus == AddCoursePageStatus.failure;

  bool get isSaving => submissionStatus == AddCourseSubmissionStatus.loading;

  bool get submissionSucceeded {
    return submissionStatus == AddCourseSubmissionStatus.success;
  }

  bool get submissionFailed {
    return submissionStatus == AddCourseSubmissionStatus.failure;
  }

  bool get hasValidName => name.trim().isNotEmpty;

  bool get hasValidDescription => description.trim().isNotEmpty;

  bool get hasValidGrade => gradeId.trim().isNotEmpty;

  bool get isValid => hasValidName && hasValidDescription && hasValidGrade;

  bool get canSubmit => isPageReady && isValid && !isSaving;

  String get gradeLabel {
    final String normalizedGradeId = gradeId.trim();

    for (final GradeEntity grade in grades) {
      if (grade.gradeId == normalizedGradeId) {
        return grade.name;
      }
    }

    return 'اختر الصف الدراسي';
  }

  String get imagePreviewSource => coverPreviewPath ?? '';

  AddCourseState copyWith({
    AddCoursePageStatus? pageStatus,
    AddCourseSubmissionStatus? submissionStatus,
    List<GradeEntity>? grades,
    String? name,
    String? description,
    String? gradeId,
    bool? isFree,
    bool? isPublished,
    CourseImageFile? selectedCover,
    bool clearSelectedCover = false,
    String? coverPreviewPath,
    bool clearCoverPreview = false,
    AppErrorModel? pageError,
    bool clearPageError = false,
    AppErrorModel? submissionError,
    bool clearSubmissionError = false,
  }) {
    return AddCourseState(
      pageStatus: pageStatus ?? this.pageStatus,
      submissionStatus: submissionStatus ?? this.submissionStatus,
      grades: grades ?? this.grades,
      name: name ?? this.name,
      description: description ?? this.description,
      gradeId: gradeId ?? this.gradeId,
      isFree: isFree ?? this.isFree,
      isPublished: isPublished ?? this.isPublished,
      selectedCover: clearSelectedCover
          ? null
          : (selectedCover ?? this.selectedCover),
      coverPreviewPath: clearCoverPreview
          ? null
          : (coverPreviewPath ?? this.coverPreviewPath),
      pageError: clearPageError ? null : (pageError ?? this.pageError),
      submissionError: clearSubmissionError
          ? null
          : (submissionError ?? this.submissionError),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    pageStatus,
    submissionStatus,
    grades,
    name,
    description,
    gradeId,
    isFree,
    isPublished,
    selectedCover,
    coverPreviewPath,
    pageError,
    submissionError,
  ];
}
