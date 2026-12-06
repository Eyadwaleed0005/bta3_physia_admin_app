import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/data/models/dummy_courses_data.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/dummy_lessons_data.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_exam_model.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'lesson_exam_state.dart';

class LessonExamCubit extends Cubit<LessonExamState> {
  LessonExamCubit()
    : super(
        LessonExamState(
          exam: LessonExamModel(id: DummyLessonsData.newExamId(), title: ''),
        ),
      );

  void begin({
    required LessonExamModel? exam,
    required String courseId,
    String? lessonId,
    String lessonTitle = '',
  }) {
    if (isClosed) return;

    emit(
      LessonExamState(
        exam:
            exam ??
            LessonExamModel(id: DummyLessonsData.newExamId(), title: ''),
        courseId: courseId,
        lessonId: lessonId,
        lessonTitle: lessonTitle,
      ),
    );
  }

  void updateTitle(String title) {
    if (isClosed) return;

    emit(state.copyWith(exam: state.exam.copyWith(title: title)));
  }

  void upsertQuestion(LessonQuestionModel question) {
    if (isClosed) return;

    emit(state.copyWith(exam: state.exam.upsertQuestion(question)));
  }

  void deleteQuestion(String questionId) {
    if (isClosed) return;

    emit(state.copyWith(exam: state.exam.removeQuestion(questionId)));
  }

  Future<LessonExamSaveOutcome> saveExam() async {
    if (isClosed || state.isSaving) return LessonExamSaveOutcome.failure;

    if (!state.exam.isValid) return LessonExamSaveOutcome.invalid;

    if (state.isDraftMode) {
      return LessonExamSaveOutcome.saved;
    }

    final String? courseId = state.courseId;
    final String? lessonId = state.lessonId;

    if (courseId == null || lessonId == null) {
      return LessonExamSaveOutcome.failure;
    }

    emit(state.copyWith(isSaving: true, clearError: true));

    final Either<AppErrorModel, CourseModel> courseResult =
        await DummyCoursesData.loadCourse(courseId);

    if (isClosed) return LessonExamSaveOutcome.failure;

    final LessonModel? lesson = courseResult.fold(
      (AppErrorModel error) {
        emit(state.copyWith(isSaving: false, errorMessage: error.message));
        return null;
      },
      (CourseModel course) {
        for (final LessonModel item in course.lessons) {
          if (item.id == lessonId) return item;
        }

        emit(
          state.copyWith(
            isSaving: false,
            errorMessage: 'تعذّر العثور على الحصة المرتبطة بهذا التدريب.',
          ),
        );
        return null;
      },
    );

    if (lesson == null || isClosed) return LessonExamSaveOutcome.failure;

    final Either<AppErrorModel, LessonModel> result =
        await DummyCoursesData.saveLesson(
          courseId,
          lesson.copyWith(exam: state.exam, clearExam: false),
        );

    if (isClosed) return LessonExamSaveOutcome.failure;

    return result.fold(
      (AppErrorModel error) {
        emit(state.copyWith(isSaving: false, errorMessage: error.message));
        return LessonExamSaveOutcome.failure;
      },
      (_) {
        emit(state.copyWith(isSaving: false, clearError: true));
        return LessonExamSaveOutcome.saved;
      },
    );
  }

  Future<LessonExamSaveOutcome> removeExam() async {
    if (isClosed || state.isSaving) return LessonExamSaveOutcome.failure;

    if (state.isDraftMode) {
      emit(
        state.copyWith(
          exam: LessonExamModel(id: DummyLessonsData.newExamId(), title: ''),
        ),
      );
      return LessonExamSaveOutcome.deleted;
    }

    final String? courseId = state.courseId;
    final String? lessonId = state.lessonId;

    if (courseId == null || lessonId == null) {
      return LessonExamSaveOutcome.failure;
    }

    emit(state.copyWith(isSaving: true, clearError: true));

    final Either<AppErrorModel, CourseModel> courseResult =
        await DummyCoursesData.loadCourse(courseId);

    if (isClosed) return LessonExamSaveOutcome.failure;

    final LessonModel? lesson = courseResult.fold(
      (AppErrorModel error) {
        emit(state.copyWith(isSaving: false, errorMessage: error.message));
        return null;
      },
      (CourseModel course) {
        for (final LessonModel item in course.lessons) {
          if (item.id == lessonId) return item;
        }

        emit(
          state.copyWith(
            isSaving: false,
            errorMessage: 'تعذّر العثور على الحصة المرتبطة بهذا التدريب.',
          ),
        );
        return null;
      },
    );

    if (lesson == null || isClosed) return LessonExamSaveOutcome.failure;

    final Either<AppErrorModel, LessonModel> result =
        await DummyCoursesData.saveLesson(
          courseId,
          lesson.copyWith(clearExam: true),
        );

    if (isClosed) return LessonExamSaveOutcome.failure;

    return result.fold(
      (AppErrorModel error) {
        emit(state.copyWith(isSaving: false, errorMessage: error.message));
        return LessonExamSaveOutcome.failure;
      },
      (_) {
        emit(
          state.copyWith(
            isSaving: false,
            clearError: true,
            exam: LessonExamModel(id: DummyLessonsData.newExamId(), title: ''),
          ),
        );
        return LessonExamSaveOutcome.deleted;
      },
    );
  }
}
