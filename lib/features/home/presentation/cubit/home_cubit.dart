import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/get_course_use_case.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/use_case/get_students_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/courses_overview_model.dart';
import '../../data/models/students_overview_model.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required GetCoursesUseCase getCoursesUseCase,
    required GetStudentsUseCase getStudentsUseCase,
  }) : _getCoursesUseCase = getCoursesUseCase,
       _getStudentsUseCase = getStudentsUseCase,
       super(const HomeState());

  final GetCoursesUseCase _getCoursesUseCase;
  final GetStudentsUseCase _getStudentsUseCase;

  bool _isFetching = false;

  Future<void> load() => _fetch();

  Future<void> refresh() {
    if (isClosed || _isFetching) return Future<void>.value();

    emit(
      state.copyWith(
        studentsStatus: HomeSectionStatus.loading,
        coursesStatus: HomeSectionStatus.loading,
        isRefreshing: true,
        clearStudentsError: true,
        clearCoursesError: true,
      ),
    );

    return _fetch();
  }

  Future<void> retryStudents() async {
    if (isClosed) return;

    emit(
      state.copyWith(
        studentsStatus: HomeSectionStatus.loading,
        clearStudentsError: true,
      ),
    );

    final result = await _loadStudentsOverview();

    if (isClosed) return;

    emit(_withStudentsResult(state, result));
  }

  Future<void> retryCourses() async {
    if (isClosed) return;

    emit(
      state.copyWith(
        coursesStatus: HomeSectionStatus.loading,
        clearCoursesError: true,
      ),
    );

    final result = await _loadCoursesOverview();

    if (isClosed) return;

    emit(_withCoursesResult(state, result));
  }

  Future<void> _fetch() async {
    if (isClosed || _isFetching) return;

    _isFetching = true;

    try {
      final (studentsResult, coursesResult) = await (
        _loadStudentsOverview(),
        _loadCoursesOverview(),
      ).wait;

      if (isClosed) return;

      emit(
        _withCoursesResult(
          _withStudentsResult(state, studentsResult),
          coursesResult,
        ),
      );
    } finally {
      _isFetching = false;
    }
  }

  Future<Either<AppErrorModel, StudentsOverviewModel>>
  _loadStudentsOverview() async {
    final result = await _getStudentsUseCase();

    return result.map(
      (List<StudentEntity> students) =>
          StudentsOverviewModel(totalStudents: students.length),
    );
  }

  Future<Either<AppErrorModel, CoursesOverviewModel>>
  _loadCoursesOverview() async {
    final result = await _getCoursesUseCase();

    return result.map(_toCoursesOverview);
  }

  CoursesOverviewModel _toCoursesOverview(List<CourseEntity> courses) {
    final List<CourseEntity> paidCourses =
        courses.where((CourseEntity course) => !course.isFree).toList()..sort(
          (CourseEntity first, CourseEntity second) =>
              second.subscriberCount.compareTo(first.subscriberCount),
        );

    final bool hasComparison = paidCourses.length >= 2;

    return CoursesOverviewModel(
      mostSubscribed: hasComparison
          ? CourseSubscription(
              title: paidCourses.first.name,
              courseId: paidCourses.first.courseId,
              subscribers: paidCourses.first.subscriberCount,
            )
          : null,
      leastSubscribed: hasComparison
          ? CourseSubscription(
              title: paidCourses.last.name,
              courseId: paidCourses.last.courseId,
              subscribers: paidCourses.last.subscriberCount,
            )
          : null,
      lastUpdatedAt: DateTime.now(),
    );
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
      // Keep stale content visible when a refresh fails.
      coursesStatus: state.hasCourses
          ? HomeSectionStatus.success
          : HomeSectionStatus.failure,
      coursesErrorMessage: message,
      isRefreshing: false,
    );
  }
}
