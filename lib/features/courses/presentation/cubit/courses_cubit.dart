import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/data/models/dummy_courses_data.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'courses_state.dart';

class CoursesCubit extends Cubit<CoursesState> {
  CoursesCubit() : super(const CoursesState());

  int _requestId = 0;
  bool _isFetching = false;

  Future<void> load() async {
    if (isClosed || _isFetching) return;

    await _fetch(showFullLoading: true);
  }

  Future<void> refresh() async {
    if (isClosed || _isFetching) return;

    await _fetch(showFullLoading: false);
  }

  void selectAccess(CourseAccess access) {
    if (isClosed || state.selectedAccess == access) return;

    emit(state.copyWith(selectedAccess: access));
  }

  Future<void> _fetch({required bool showFullLoading}) async {
    _isFetching = true;
    final int requestId = ++_requestId;

    if (showFullLoading) {
      emit(state.copyWith(status: CoursesStatus.loading, clearError: true));
    } else {
      emit(state.copyWith(isRefreshing: true, clearError: true));
    }

    final Either<AppErrorModel, List<CourseModel>> result =
        await DummyCoursesData.load();

    if (isClosed || requestId != _requestId) {
      _isFetching = false;
      return;
    }

    result.fold(
      (AppErrorModel error) => emit(
        state.copyWith(
          status: state.hasCourses
              ? CoursesStatus.success
              : CoursesStatus.failure,
          isRefreshing: false,
          errorMessage: error.message,
        ),
      ),
      (List<CourseModel> courses) => emit(
        CoursesState(
          status: courses.isEmpty ? CoursesStatus.empty : CoursesStatus.success,
          courses: courses,
          selectedAccess: state.selectedAccess,
        ),
      ),
    );

    _isFetching = false;
  }

  @override
  Future<void> close() {
    _requestId++;
    return super.close();
  }
}
