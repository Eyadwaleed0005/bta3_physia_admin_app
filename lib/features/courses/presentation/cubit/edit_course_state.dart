import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_image_file.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:equatable/equatable.dart';

enum EditCoursePageStatus { initial, loading, ready, failure }

enum EditCourseActionStatus {
  idle,
  saving,
  saveSuccess,
  saveFailure,
  deleting,
  deleteSuccess,
  deleteFailure,
}

class EditCourseState extends Equatable {
  const EditCourseState({
    this.pageStatus = EditCoursePageStatus.initial,
    this.actionStatus = EditCourseActionStatus.idle,
    this.course,
    this.grades = const <GradeEntity>[],
    this.name = '',
    this.description = '',
    this.gradeId = '',
    this.isFree = false,
    this.isPublished = false,
    this.replacementCover,
    this.coverPreviewPath = '',
    this.removeCurrentImage = false,
    this.pageError,
    this.actionError,
  });

  final EditCoursePageStatus pageStatus;
  final EditCourseActionStatus actionStatus;
  final CourseEntity? course;
  final List<GradeEntity> grades;

  final String name;
  final String description;
  final String gradeId;
  final bool isFree;
  final bool isPublished;

  final CourseImageFile? replacementCover;
  final String coverPreviewPath;
  final bool removeCurrentImage;

  final AppErrorModel? pageError;
  final AppErrorModel? actionError;

  bool get isInitial => pageStatus == EditCoursePageStatus.initial;

  bool get isPageLoading {
    return pageStatus == EditCoursePageStatus.initial ||
        pageStatus == EditCoursePageStatus.loading;
  }

  bool get isPageReady => pageStatus == EditCoursePageStatus.ready;

  bool get hasPageFailure => pageStatus == EditCoursePageStatus.failure;

  bool get isSaving => actionStatus == EditCourseActionStatus.saving;

  bool get saveSucceeded => actionStatus == EditCourseActionStatus.saveSuccess;

  bool get saveFailed => actionStatus == EditCourseActionStatus.saveFailure;

  bool get isDeleting => actionStatus == EditCourseActionStatus.deleting;

  bool get deleteSucceeded {
    return actionStatus == EditCourseActionStatus.deleteSuccess;
  }

  bool get deleteFailed => actionStatus == EditCourseActionStatus.deleteFailure;

  bool get isActionInProgress => isSaving || isDeleting;

  bool get isActionIdle => actionStatus == EditCourseActionStatus.idle;

  bool get hasValidName => name.trim().isNotEmpty;

  bool get hasValidDescription => description.trim().isNotEmpty;

  bool get hasValidGrade => gradeId.trim().isNotEmpty;

  bool get isFormValid => hasValidName && hasValidDescription && hasValidGrade;

  bool get hasChanges {
    final CourseEntity? current = course;

    if (current == null) return false;

    return name.trim() != current.name.trim() ||
        description.trim() != current.description.trim() ||
        gradeId.trim() != current.grade.trim() ||
        isFree != current.isFree ||
        isPublished != current.isPublished ||
        replacementCover != null ||
        removeCurrentImage;
  }

  bool get canSave {
    return isPageReady && !isActionInProgress && isFormValid && hasChanges;
  }

  bool get canDelete => isPageReady && !isActionInProgress && course != null;

  String get gradeLabel {
    final String normalizedGradeId = gradeId.trim();

    for (final GradeEntity grade in grades) {
      if (grade.gradeId == normalizedGradeId) {
        return grade.name;
      }
    }

    return 'اختر الصف الدراسي';
  }

  String get imagePreviewSource => coverPreviewPath;

  EditCourseState copyWith({
    EditCoursePageStatus? pageStatus,
    EditCourseActionStatus? actionStatus,
    CourseEntity? course,
    List<GradeEntity>? grades,
    String? name,
    String? description,
    String? gradeId,
    bool? isFree,
    bool? isPublished,
    CourseImageFile? replacementCover,
    bool clearReplacementCover = false,
    String? coverPreviewPath,
    bool? removeCurrentImage,
    AppErrorModel? pageError,
    bool clearPageError = false,
    AppErrorModel? actionError,
    bool clearActionError = false,
  }) {
    return EditCourseState(
      pageStatus: pageStatus ?? this.pageStatus,
      actionStatus: actionStatus ?? this.actionStatus,
      course: course ?? this.course,
      grades: grades ?? this.grades,
      name: name ?? this.name,
      description: description ?? this.description,
      gradeId: gradeId ?? this.gradeId,
      isFree: isFree ?? this.isFree,
      isPublished: isPublished ?? this.isPublished,
      replacementCover: clearReplacementCover
          ? null
          : (replacementCover ?? this.replacementCover),
      coverPreviewPath: coverPreviewPath ?? this.coverPreviewPath,
      removeCurrentImage: removeCurrentImage ?? this.removeCurrentImage,
      pageError: clearPageError ? null : (pageError ?? this.pageError),
      actionError: clearActionError
          ? null
          : (actionError ?? this.actionError),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    pageStatus,
    actionStatus,
    course,
    grades,
    name,
    description,
    gradeId,
    isFree,
    isPublished,
    replacementCover,
    coverPreviewPath,
    removeCurrentImage,
    pageError,
    actionError,
  ];
}
