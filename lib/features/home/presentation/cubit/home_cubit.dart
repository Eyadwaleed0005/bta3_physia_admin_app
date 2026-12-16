import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/get_course_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/courses_overview_model.dart';
import '../../data/models/dummy_dashboard_data.dart';
import '../../data/models/students_overview_model.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({required GetCoursesUseCase getCoursesUseCase})
    : _getCoursesUseCase = getCoursesUseCase,
      super(const HomeState());

  final GetCoursesUseCase _getCoursesUseCase;

  static const String _unexpectedErrorMessage =
      'حصل خطأ غير متوقع أثناء تحميل لوحة التحكم. حاول مرة أخرى.';

  int _studentsRequestId = 0;
  int _coursesRequestId = 0;
  bool _isFetchingAll = false;
  bool _isRetryingStudents = false;
  bool _isRetryingCourses = false;

  Future<void> load() async {
    if (isClosed || _isFetchingAll) return;

    emit(const HomeState());
    await _fetchAll();
  }

  Future<void> refresh() async {
    if (isClosed || _isFetchingAll) return;

    emit(
      state.copyWith(
        isRefreshing: true,
        clearStudentsError: true,
        clearCoursesError: true,
      ),
    );
    await _fetchAll();
  }

  /// Reloads only the students section, leaving the courses section untouched.
  Future<void> retryStudents() async {
    if (isClosed || _isRetryingStudents) return;

    _isRetryingStudents = true;
    final int requestId = ++_studentsRequestId;

    emit(
      state.copyWith(
        studentsStatus: HomeSectionStatus.loading,
        clearStudentsError: true,
      ),
    );

    try {
      final Either<AppErrorModel, StudentsOverviewModel> result =
          await DummyDashboardData.loadStudents();

      if (isClosed || requestId != _studentsRequestId) return;

      emit(_withStudentsResult(state, result));
    } catch (_) {
      if (isClosed || requestId != _studentsRequestId) return;

      emit(_withStudentsFailure(state, _unexpectedErrorMessage));
    } finally {
      _isRetryingStudents = false;
    }
  }

  /// Reloads only the courses section, leaving the students section untouched.
  Future<void> retryCourses() async {
    if (isClosed || _isRetryingCourses) return;

    _isRetryingCourses = true;
    final int requestId = ++_coursesRequestId;

    emit(
      state.copyWith(
        coursesStatus: HomeSectionStatus.loading,
        clearCoursesError: true,
      ),
    );

    try {
      final Either<AppErrorModel, CoursesOverviewModel> result =
          await _loadCoursesOverview();

      if (isClosed || requestId != _coursesRequestId) return;

      emit(_withCoursesResult(state, result));
    } catch (_) {
      if (isClosed || requestId != _coursesRequestId) return;

      emit(_withCoursesFailure(state, _unexpectedErrorMessage));
    } finally {
      _isRetryingCourses = false;
    }
  }

  Future<Either<AppErrorModel, CoursesOverviewModel>>
  _loadCoursesOverview() async {
    final Either<AppErrorModel, List<CourseEntity>> result =
        await _getCoursesUseCase();

    return result.map(_toCoursesOverview);
  }

  CoursesOverviewModel _toCoursesOverview(List<CourseEntity> courses) {
    final List<CourseEntity> paidCourses =
        courses.where((CourseEntity course) => !course.isFree).toList()
          ..sort(
            (CourseEntity first, CourseEntity second) => second.subscriberCount
                .compareTo(first.subscriberCount),
          );

    final bool hasComparison = paidCourses.length >= 2;

    return CoursesOverviewModel(
      mostSubscribed: hasComparison
          ? _toSubscription(paidCourses.first)
          : null,
      leastSubscribed: hasComparison
          ? _toSubscription(paidCourses.last)
          : null,
      lastUpdatedAt: DateTime.now(),
    );
  }

  CourseSubscription _toSubscription(CourseEntity course) {
    return CourseSubscription(
      title: course.name,
      courseId: course.courseId,
      subscribers: course.subscriberCount,
    );
  }

  Future<void> _fetchAll() async {
    if (isClosed || _isFetchingAll) return;

    _isFetchingAll = true;
    final int studentsRequestId = ++_studentsRequestId;
    final int coursesRequestId = ++_coursesRequestId;

    try {
      final Future<Either<AppErrorModel, StudentsOverviewModel>>
      studentsFuture = DummyDashboardData.loadStudents();
      final Future<Either<AppErrorModel, CoursesOverviewModel>> coursesFuture =
          _loadCoursesOverview();

      final Either<AppErrorModel, StudentsOverviewModel> studentsResult =
          await studentsFuture;
      final Either<AppErrorModel, CoursesOverviewModel> coursesResult =
          await coursesFuture;

      if (isClosed) return;

      HomeState next = state.copyWith(isRefreshing: false);

      if (studentsRequestId == _studentsRequestId) {
        next = _withStudentsResult(next, studentsResult);
      }

      if (coursesRequestId == _coursesRequestId) {
        next = _withCoursesResult(next, coursesResult);
      }

      emit(next);
    } catch (_) {
      if (isClosed) return;

      HomeState next = state.copyWith(isRefreshing: false);

      if (studentsRequestId == _studentsRequestId) {
        next = _withStudentsFailure(next, _unexpectedErrorMessage);
      }

      if (coursesRequestId == _coursesRequestId) {
        next = _withCoursesFailure(next, _unexpectedErrorMessage);
      }

      emit(next);
    } finally {
      _isFetchingAll = false;
    }
  }

  HomeState _withStudentsResult(
    HomeState state,
    Either<AppErrorModel, StudentsOverviewModel> result,
  ) {
    return result.fold(
      (AppErrorModel error) => _withStudentsFailure(state, error.message),
      (StudentsOverviewModel students) => state.copyWith(
        studentsStatus: students.hasStudents
            ? HomeSectionStatus.success
            : HomeSectionStatus.empty,
        students: students,
        clearStudentsError: true,
        isRefreshing: false,
      ),
    );
  }

  HomeState _withCoursesResult(
    HomeState state,
    Either<AppErrorModel, CoursesOverviewModel> result,
  ) {
    return result.fold(
      (AppErrorModel error) => _withCoursesFailure(state, error.message),
      (CoursesOverviewModel courses) => state.copyWith(
        coursesStatus: courses.hasComparisons
            ? HomeSectionStatus.success
            : HomeSectionStatus.empty,
        courses: courses,
        clearCoursesError: true,
        isRefreshing: false,
      ),
    );
  }

  HomeState _withStudentsFailure(HomeState state, String message) {
    return state.copyWith(
      // Keep stale content visible when a refresh fails.
      studentsStatus: state.hasStudents
          ? HomeSectionStatus.success
          : HomeSectionStatus.failure,
      studentsErrorMessage: message,
      isRefreshing: false,
    );
  }

  HomeState _withCoursesFailure(HomeState state, String message) {
    return state.copyWith(
      coursesStatus: state.hasCourses
          ? HomeSectionStatus.success
          : HomeSectionStatus.failure,
      coursesErrorMessage: message,
      isRefreshing: false,
    );
  }

  @override
  Future<void> close() {
    // Invalidate any in-flight responses.
    _studentsRequestId++;
    _coursesRequestId++;
    return super.close();
  }
}
