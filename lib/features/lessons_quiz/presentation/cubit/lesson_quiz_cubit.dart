import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/data/models/dummy_courses_data.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/dummy_lessons_data.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/data/models/lesson_quiz_model.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'lesson_quiz_state.dart';

class LessonQuizCubit extends Cubit<LessonQuizState> {
  LessonQuizCubit()
    : super(
        LessonQuizState(
          exam: LessonQuizModel(id: DummyLessonsData.newExamId(), title: ''),
        ),
      );

  void begin({
    required LessonQuizModel? exam,
    required String courseId,
    String? lessonId,
    String lessonTitle = '',
  }) {
    if (isClosed) return;

    emit(
      LessonQuizState(
        exam:
            exam ??
            LessonQuizModel(id: DummyLessonsData.newExamId(), title: ''),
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

  void upsertQuestion(LessonQuizQuestionModel question) {
    if (isClosed) return;

    emit(state.copyWith(exam: state.exam.upsertQuestion(question)));
  }

  void deleteQuestion(String questionId) {
    if (isClosed) return;

    emit(state.copyWith(exam: state.exam.removeQuestion(questionId)));
  }

  Future<LessonQuizSaveOutcome> saveExam() async {
    if (isClosed || state.isSaving) return LessonQuizSaveOutcome.failure;

    if (!state.exam.isValid) return LessonQuizSaveOutcome.invalid;

    if (state.isDraftMode) {
      return LessonQuizSaveOutcome.saved;
    }

    final String? courseId = state.courseId;
    final String? lessonId = state.lessonId;

    if (courseId == null || lessonId == null) {
      return LessonQuizSaveOutcome.failure;
    }

    emit(state.copyWith(isSaving: true, clearError: true));

    final Either<AppErrorModel, CourseModel> courseResult =
        await DummyCoursesData.loadCourse(courseId);

    if (isClosed) return LessonQuizSaveOutcome.failure;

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

    if (lesson == null || isClosed) return LessonQuizSaveOutcome.failure;

    final Either<AppErrorModel, LessonModel> result =
        await DummyCoursesData.saveLesson(
          courseId,
          lesson.copyWith(exam: state.exam, clearExam: false),
        );

    if (isClosed) return LessonQuizSaveOutcome.failure;

    return result.fold(
      (AppErrorModel error) {
        emit(state.copyWith(isSaving: false, errorMessage: error.message));
        return LessonQuizSaveOutcome.failure;
      },
      (_) {
        emit(state.copyWith(isSaving: false, clearError: true));
        return LessonQuizSaveOutcome.saved;
      },
    );
  }

  Future<LessonQuizSaveOutcome> removeExam() async {
    if (isClosed || state.isSaving) return LessonQuizSaveOutcome.failure;

    if (state.isDraftMode) {
      emit(
        state.copyWith(
          exam: LessonQuizModel(id: DummyLessonsData.newExamId(), title: ''),
        ),
      );
      return LessonQuizSaveOutcome.deleted;
    }

    final String? courseId = state.courseId;
    final String? lessonId = state.lessonId;

    if (courseId == null || lessonId == null) {
      return LessonQuizSaveOutcome.failure;
    }

    emit(state.copyWith(isSaving: true, clearError: true));

    final Either<AppErrorModel, CourseModel> courseResult =
        await DummyCoursesData.loadCourse(courseId);

    if (isClosed) return LessonQuizSaveOutcome.failure;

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

    if (lesson == null || isClosed) return LessonQuizSaveOutcome.failure;

    final Either<AppErrorModel, LessonModel> result =
        await DummyCoursesData.saveLesson(
          courseId,
          lesson.copyWith(clearExam: true),
        );

    if (isClosed) return LessonQuizSaveOutcome.failure;

    return result.fold(
      (AppErrorModel error) {
        emit(state.copyWith(isSaving: false, errorMessage: error.message));
        return LessonQuizSaveOutcome.failure;
      },
      (_) {
        emit(
          state.copyWith(
            isSaving: false,
            clearError: true,
            exam: LessonQuizModel(id: DummyLessonsData.newExamId(), title: ''),
          ),
        );
        return LessonQuizSaveOutcome.deleted;
      },
    );
  }
}
