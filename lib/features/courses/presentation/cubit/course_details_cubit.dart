import 'package:bta3_physia_admin/app/routes/app_images_routes.dart';
import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_draft.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/data/models/dummy_courses_data.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';
import 'package:bta3_physia_admin/features/students/data/models/dummy_students_data.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'course_details_state.dart';

enum EnrollmentOutcome { enrolled, gradeMismatch, alreadySubscribed, failure }

class CourseDetailsCubit extends Cubit<CourseDetailsState> {
  CourseDetailsCubit() : super(const CourseDetailsState());

  int _requestId = 0;
  bool _isStudentsFetching = false;
  String? _courseId;

  Future<void> load(String courseId) async {
    _courseId = courseId;

    if (isClosed) return;

    emit(const CourseDetailsState());
    await _fetch();
  }

  Future<void> retry() async {
    if (isClosed || _courseId == null) return;

    emit(
      state.copyWith(
        courseStatus: CourseStatus.loading,
        clearCourseError: true,
      ),
    );
    await _fetch();
  }

  Future<void> refreshSelectedCourse() async {
    final CourseModel? current = state.selectedCourse;

    if (isClosed || current == null) return;

    final int requestId = ++_requestId;
    final Either<AppErrorModel, CourseModel> result =
        await DummyCoursesData.loadCourse(current.id);

    if (isClosed || requestId != _requestId) return;

    result.fold((_) {}, (CourseModel course) {
      if (isClosed) return;

      emit(state.copyWith(selectedCourse: course));
    });
  }

  void beginDataEdit(CourseDraft draft) {
    if (isClosed) return;

    emit(state.copyWith(draft: draft, isCreatingCourse: false));
  }

  void beginCreateCourse() {
    if (isClosed) return;

    emit(
      const CourseDetailsState(
        courseStatus: CourseStatus.success,
        draft: CourseDraft(
          title: '',
          description: '',
          coverAsset: '',
          gradeId: '',
        ),
        isCreatingCourse: true,
      ),
    );
  }

  void updateDraft(CourseDraft draft) {
    if (isClosed) return;

    emit(state.copyWith(draft: draft));
  }

  Future<bool> saveDraft(CourseDraft draft) async {
    final CourseModel? current = state.selectedCourse;

    if (current == null || !draft.isValid || state.isSaving) return false;

    emit(state.copyWith(isSaving: true, clearCourseError: true));

    final Either<AppErrorModel, CourseModel> result =
        await DummyCoursesData.save(draft.applyTo(current));

    if (isClosed) return false;

    return result.fold(
      (AppErrorModel error) {
        emit(
          state.copyWith(isSaving: false, courseErrorMessage: error.message),
        );
        return false;
      },
      (CourseModel saved) {
        _emitSaved(saved);
        return true;
      },
    );
  }

  Future<bool> createCourse(
    CourseDraft draft, {
    String? draftLessonsCourseId,
  }) async {
    if (!draft.isValid || state.isSaving) return false;

    emit(state.copyWith(isSaving: true, clearCourseError: true));

    final CourseModel course = CourseModel(
      id: 'course_${DateTime.now().millisecondsSinceEpoch}',
      title: draft.title.trim(),
      description: draft.description.trim(),
      gradeId: draft.gradeId,
      coverAsset: _resolveCover(draft.coverAsset),
      access: draft.access,
      lessons: draftLessonsCourseId == null
          ? const <LessonModel>[]
          : DummyCoursesData.draftLessonsOf(draftLessonsCourseId),
    );

    final Either<AppErrorModel, CourseModel> result =
        await DummyCoursesData.save(course);

    if (isClosed) return false;

    return result.fold(
      (AppErrorModel error) {
        emit(
          state.copyWith(isSaving: false, courseErrorMessage: error.message),
        );
        return false;
      },
      (CourseModel saved) {
        if (draftLessonsCourseId != null) {
          DummyCoursesData.deleteDraftCourse(draftLessonsCourseId);
        }

        emit(
          CourseDetailsState(
            courseStatus: CourseStatus.success,
            selectedCourse: saved,
            draft: CourseDraft.fromCourse(saved),
          ),
        );
        return true;
      },
    );
  }

  Future<bool> deleteSelectedCourse() async {
    final CourseModel? current = state.selectedCourse;

    if (current == null) return false;

    final Either<AppErrorModel, Unit> result = await DummyCoursesData.delete(
      current.id,
    );

    if (isClosed) return false;

    return result.fold(
      (AppErrorModel error) {
        emit(state.copyWith(courseErrorMessage: error.message));
        return false;
      },
      (_) {
        emit(const CourseDetailsState());
        return true;
      },
    );
  }

  bool isStudentSubscribed(StudentModel student) {
    final CourseModel? current = state.selectedCourse;

    if (current == null) return false;

    return current.subscribers.any(
      (CourseSubscriberModel subscriber) => subscriber.studentId == student.id,
    );
  }

  String enrollmentLabel(StudentModel student) {
    final CourseModel? current = state.selectedCourse;

    if (current == null) return '';
    if (student.gradeId != current.gradeId) {
      return 'صف مختلف';
    }
    if (isStudentSubscribed(student)) {
      return 'مفعل';
    }

    return 'غير مفعل';
  }

  EnrollmentOutcome? validateEnrollment(StudentModel student) {
    final CourseModel? current = state.selectedCourse;

    if (current == null) return EnrollmentOutcome.failure;
    if (student.gradeId != current.gradeId) {
      return EnrollmentOutcome.gradeMismatch;
    }
    if (isStudentSubscribed(student)) {
      return EnrollmentOutcome.alreadySubscribed;
    }

    return null;
  }

  Future<EnrollmentOutcome> enroll(StudentModel student) async {
    final EnrollmentOutcome? blocker = validateEnrollment(student);

    if (blocker != null) return blocker;

    final CourseModel current = state.selectedCourse!;
    final List<CourseSubscriberModel> subscribers = <CourseSubscriberModel>[
      ...current.subscribers,
      CourseSubscriberModel(
        studentId: student.id,
        name: student.name,
        email: student.email,
        gradeId: student.gradeId,
      ),
    ];

    final Either<AppErrorModel, CourseModel> result =
        await DummyCoursesData.save(current.copyWith(subscribers: subscribers));

    if (isClosed) return EnrollmentOutcome.failure;

    return result.fold(
      (AppErrorModel error) {
        emit(state.copyWith(courseErrorMessage: error.message));
        return EnrollmentOutcome.failure;
      },
      (CourseModel saved) {
        _emitSaved(saved);
        return EnrollmentOutcome.enrolled;
      },
    );
  }

  Future<bool> setSubscriberBlocked(String studentId, bool isBlocked) async {
    final CourseModel? current = state.selectedCourse;

    if (current == null) return false;

    final List<CourseSubscriberModel> subscribers = <CourseSubscriberModel>[
      for (final CourseSubscriberModel subscriber in current.subscribers)
        subscriber.studentId == studentId
            ? subscriber.copyWith(isBlocked: isBlocked)
            : subscriber,
    ];

    final Either<AppErrorModel, CourseModel> result =
        await DummyCoursesData.save(current.copyWith(subscribers: subscribers));

    if (isClosed) return false;

    return result.fold(
      (AppErrorModel error) {
        emit(state.copyWith(courseErrorMessage: error.message));
        return false;
      },
      (CourseModel saved) {
        _emitSaved(saved);
        return true;
      },
    );
  }

  Future<void> loadStudentsForSearch() async {
    if (isClosed || _isStudentsFetching || state.students.isNotEmpty) return;

    _isStudentsFetching = true;
    emit(state.copyWith(isStudentsLoading: true, clearStudentsError: true));

    final Either<AppErrorModel, List<StudentModel>> result =
        await DummyStudentsData.load();

    _isStudentsFetching = false;

    if (isClosed) return;

    result.fold(
      (AppErrorModel error) => emit(
        state.copyWith(
          isStudentsLoading: false,
          studentsErrorMessage: error.message,
        ),
      ),
      (List<StudentModel> students) => emit(
        state.copyWith(
          isStudentsLoading: false,
          students: students,
          clearStudentsError: true,
        ),
      ),
    );
  }

  void updateSearchQuery(String query) {
    if (isClosed) return;

    emit(state.copyWith(searchQuery: query));
  }

  void clearSearch() {
    updateSearchQuery('');
  }

  void _emitSaved(CourseModel saved) {
    emit(
      state.copyWith(
        courseStatus: CourseStatus.success,
        selectedCourse: saved,
        isSaving: false,
        draft: CourseDraft.fromCourse(saved),
        clearCourseError: true,
      ),
    );
  }

  Future<void> _fetch() async {
    final String? courseId = _courseId;

    if (courseId == null) return;

    final int requestId = ++_requestId;

    final Either<AppErrorModel, CourseModel> result =
        await DummyCoursesData.loadCourse(courseId);

    if (isClosed || requestId != _requestId) return;

    result.fold(
      (AppErrorModel error) => emit(
        state.copyWith(
          courseStatus: CourseStatus.failure,
          courseErrorMessage: error.message,
        ),
      ),
      (CourseModel course) => emit(
        state.copyWith(
          courseStatus: CourseStatus.success,
          selectedCourse: course,
          draft: CourseDraft.fromCourse(course),
          clearCourseError: true,
        ),
      ),
    );
  }

  String _resolveCover(String coverAsset) {
    return coverAsset.trim().isEmpty ? AppImage().courseBanner : coverAsset;
  }

  @override
  Future<void> close() {
    _requestId++;
    return super.close();
  }
}
