import 'dart:async';

import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/lessons/domain/entities/lesson_entity.dart';
import 'package:bta3_physia_admin/features/lessons/domain/use_case/stream_lessons_use_case.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/view_lessons_state.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ViewLessonsCubit extends Cubit<ViewLessonsState> {
  ViewLessonsCubit({required StreamLessonsUseCase streamLessonsUseCase})
    : _streamLessonsUseCase = streamLessonsUseCase,
      super(const ViewLessonsInitial());

  final StreamLessonsUseCase _streamLessonsUseCase;

  StreamSubscription<Either<AppErrorModel, List<LessonEntity>>>?
  _lessonsSubscription;

  bool _isInitializing = false;
  String? _courseId;

  Future<void> initialize({required String courseId}) async {
    final String normalizedCourseId = courseId.trim();

    if (normalizedCourseId.isEmpty || _isInitializing || isClosed) {
      return;
    }

    _courseId = normalizedCourseId;
    _isInitializing = true;

    try {
      await _cancelSubscription();

      if (isClosed) {
        return;
      }

      emit(const ViewLessonsLoading());

      _lessonsSubscription = _streamLessonsUseCase(
        courseId: normalizedCourseId,
      ).listen(_onLessonsResult);
    } finally {
      _isInitializing = false;
    }
  }

  Future<void> retry() async {
    final String? courseId = _courseId;

    if (courseId == null) return;

    await initialize(courseId: courseId);
  }

  void _onLessonsResult(Either<AppErrorModel, List<LessonEntity>> result) {
    if (isClosed) {
      return;
    }

    result.fold(
      (AppErrorModel error) {
        if (state is! ViewLessonsSuccess) {
          emit(ViewLessonsFailure(error: error));
        }
      },
      (List<LessonEntity> lessons) => emit(
        ViewLessonsSuccess(lessons: List<LessonEntity>.unmodifiable(lessons)),
      ),
    );
  }

  Future<void> _cancelSubscription() async {
    await _lessonsSubscription?.cancel();

    _lessonsSubscription = null;
  }

  @override
  Future<void> close() async {
    await _cancelSubscription();

    return super.close();
  }
}
