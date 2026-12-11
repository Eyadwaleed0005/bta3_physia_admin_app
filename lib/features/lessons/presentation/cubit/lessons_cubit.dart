import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/data/models/dummy_courses_data.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/dummy_lessons_data.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_draft.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/data/models/lesson_quiz_model.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'lessons_state.dart';

class LessonsCubit extends Cubit<LessonsState> {
  LessonsCubit() : super(const LessonsState());

  int _requestId = 0;

  Future<void> load(String courseId, {String courseTitle = ''}) async {
    if (isClosed) return;

    emit(
      LessonsState(
        courseId: courseId,
        courseTitle: courseTitle,
        status: LessonsStatus.loading,
      ),
    );
    await _fetch(courseId);
  }

  Future<void> retry() async {
    final String? courseId = state.courseId;

    if (isClosed || courseId == null) return;

    emit(state.copyWith(status: LessonsStatus.loading, clearError: true));
    await _fetch(courseId);
  }

  void beginCreateLesson() {
    if (isClosed) return;

    emit(
      state.copyWith(
        draft: const LessonDraft(),
        isCreatingLesson: true,
        clearSelectedLesson: true,
        clearError: true,
      ),
    );
  }

  void beginEditLesson(LessonModel lesson) {
    if (isClosed) return;

    emit(
      state.copyWith(
        selectedLesson: lesson,
        draft: LessonDraft.fromLesson(lesson),
        isCreatingLesson: false,
        clearError: true,
      ),
    );
  }

  void updateDraft(LessonDraft draft) {
    if (isClosed) return;

    emit(state.copyWith(draft: draft));
  }

  void updateDraftExam(LessonQuizModel? exam) {
    final LessonDraft? current = state.draft;

    if (isClosed || current == null) return;

    emit(
      state.copyWith(
        draft: exam == null
            ? current.copyWith(clearExam: true)
            : current.copyWith(exam: exam),
      ),
    );
  }

  Future<LessonSaveOutcome> saveChanges({required bool published}) {
    return _persistDraft(
      status: published ? LessonStatus.published : LessonStatus.unpublished,
      requirePublishedContent: published,
    );
  }

  Future<LessonSaveOutcome> _persistDraft({
    required LessonStatus status,
    required bool requirePublishedContent,
  }) async {
    final LessonDraft? draft = state.draft;
    final String? courseId = state.courseId;

    if (draft == null || courseId == null || state.isSaving) {
      return LessonSaveOutcome.failure;
    }

    if (!draft.isValid) return LessonSaveOutcome.invalidName;

    if (requirePublishedContent) {
      if (!draft.hasValidVideo) return LessonSaveOutcome.invalidVideo;
      if (!draft.hasCompleteExam) return LessonSaveOutcome.invalidExam;
    }

    emit(state.copyWith(isSaving: true, clearError: true));

    final LessonModel? existing = state.selectedLesson;
    final LessonModel lesson = existing == null
        ? draft.toNewLesson(id: DummyLessonsData.newLessonId(), status: status)
        : draft.applyTo(existing, status: status);

    final Either<AppErrorModel, LessonModel> result =
        await DummyCoursesData.saveLesson(courseId, lesson);

    if (isClosed) return LessonSaveOutcome.failure;

    return result.fold(
      (AppErrorModel error) {
        emit(state.copyWith(isSaving: false, errorMessage: error.message));
        return LessonSaveOutcome.failure;
      },
      (LessonModel saved) {
        _emitSaved(saved);
        return LessonSaveOutcome.saved;
      },
    );
  }

  Future<bool> deleteSelectedLesson() async {
    final LessonModel? selected = state.selectedLesson;
    final String? courseId = state.courseId;

    if (selected == null || courseId == null || state.isSaving) return false;

    emit(state.copyWith(isSaving: true, clearError: true));

    final Either<AppErrorModel, Unit> result =
        await DummyCoursesData.deleteLesson(courseId, selected.id);

    if (isClosed) return false;

    return result.fold(
      (AppErrorModel error) {
        emit(state.copyWith(isSaving: false, errorMessage: error.message));
        return false;
      },
      (_) {
        emit(
          state.copyWith(
            lessons: state.lessons
                .where((LessonModel lesson) => lesson.id != selected.id)
                .toList(growable: false),
            isSaving: false,
            clearSelectedLesson: true,
            clearDraft: true,
            isCreatingLesson: false,
            clearError: true,
          ),
        );
        return true;
      },
    );
  }

  Future<void> refreshSelectedLesson() async {
    final String? courseId = state.courseId;

    if (isClosed || courseId == null) return;

    final Either<AppErrorModel, CourseModel> result =
        await DummyCoursesData.loadCourse(courseId);

    if (isClosed) return;

    result.fold((_) {}, (CourseModel course) {
      final String? selectedId = state.selectedLesson?.id;
      LessonModel? refreshed;

      if (selectedId != null) {
        for (final LessonModel lesson in course.lessons) {
          if (lesson.id == selectedId) {
            refreshed = lesson;
            break;
          }
        }
      }

      emit(
        state.copyWith(
          lessons: course.lessons,
          courseTitle: course.title,
          selectedLesson: refreshed,
          clearSelectedLesson: refreshed == null,
          draft: refreshed == null
              ? state.draft
              : LessonDraft.fromLesson(refreshed),
        ),
      );
    });
  }

  void _emitSaved(LessonModel saved) {
    final List<LessonModel> lessons = List<LessonModel>.of(state.lessons);
    final int index = lessons.indexWhere(
      (LessonModel lesson) => lesson.id == saved.id,
    );

    if (index == -1) {
      lessons.add(saved);
    } else {
      lessons[index] = saved;
    }

    emit(
      state.copyWith(
        status: LessonsStatus.success,
        lessons: lessons,
        selectedLesson: saved,
        draft: LessonDraft.fromLesson(saved),
        isCreatingLesson: false,
        isSaving: false,
        clearError: true,
      ),
    );
  }

  Future<void> _fetch(String courseId) async {
    final int requestId = ++_requestId;

    final Either<AppErrorModel, CourseModel> result =
        await DummyCoursesData.loadCourse(courseId);

    if (isClosed || requestId != _requestId) return;

    result.fold(
      (AppErrorModel error) => emit(
        state.copyWith(
          status: LessonsStatus.failure,
          errorMessage: error.message,
        ),
      ),
      (CourseModel course) => emit(
        state.copyWith(
          status: LessonsStatus.success,
          courseTitle: course.title,
          lessons: course.lessons,
          clearError: true,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _requestId++;
    return super.close();
  }
}
