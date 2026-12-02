import 'package:bta3_physia_admin/features/lessons/data/models/lesson_draft.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';
import 'package:equatable/equatable.dart';

enum LessonsStatus { loading, success, failure }

enum LessonSaveOutcome {
  saved,
  invalidName,
  invalidVideo,
  invalidExam,
  failure,
}

class LessonsState extends Equatable {
  const LessonsState({
    this.status = LessonsStatus.loading,
    this.courseId,
    this.courseTitle = '',
    this.lessons = const <LessonModel>[],
    this.errorMessage,
    this.selectedLesson,
    this.draft,
    this.isCreatingLesson = false,
    this.isSaving = false,
  });

  final LessonsStatus status;
  final String? courseId;
  final String courseTitle;
  final List<LessonModel> lessons;
  final String? errorMessage;

  final LessonModel? selectedLesson;
  final LessonDraft? draft;
  final bool isCreatingLesson;
  final bool isSaving;

  bool get isLoaded => status == LessonsStatus.success;

  bool get isEmpty => lessons.isEmpty;

  bool get isEditingExistingLesson => selectedLesson != null;

  int get lessonCount => lessons.length;

  LessonsState copyWith({
    LessonsStatus? status,
    String? courseId,
    String? courseTitle,
    List<LessonModel>? lessons,
    String? errorMessage,
    bool clearError = false,
    LessonModel? selectedLesson,
    bool clearSelectedLesson = false,
    LessonDraft? draft,
    bool clearDraft = false,
    bool? isCreatingLesson,
    bool? isSaving,
  }) {
    return LessonsState(
      status: status ?? this.status,
      courseId: courseId ?? this.courseId,
      courseTitle: courseTitle ?? this.courseTitle,
      lessons: lessons ?? this.lessons,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      selectedLesson: clearSelectedLesson
          ? null
          : (selectedLesson ?? this.selectedLesson),
      draft: clearDraft ? null : (draft ?? this.draft),
      isCreatingLesson: isCreatingLesson ?? this.isCreatingLesson,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    courseId,
    courseTitle,
    lessons,
    errorMessage,
    selectedLesson,
    draft,
    isCreatingLesson,
    isSaving,
  ];
}
