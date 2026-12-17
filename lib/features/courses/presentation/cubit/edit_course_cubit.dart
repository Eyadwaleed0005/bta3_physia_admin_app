import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_image_file.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/get_course_by_id_use_case.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/update_course_use_case.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'edit_course_state.dart';

class EditCourseCubit extends Cubit<EditCourseState> {
  EditCourseCubit({
    required GetCourseByIdUseCase getCourseByIdUseCase,
    required UpdateCourseUseCase updateCourseUseCase,
    required GetActiveGradesUseCase getActiveGradesUseCase,
  }) : _getCourseByIdUseCase = getCourseByIdUseCase,
       _updateCourseUseCase = updateCourseUseCase,
       _getActiveGradesUseCase = getActiveGradesUseCase,
       super(const EditCourseState());

  final GetCourseByIdUseCase _getCourseByIdUseCase;
  final UpdateCourseUseCase _updateCourseUseCase;
  final GetActiveGradesUseCase _getActiveGradesUseCase;

  String? _courseId;
  bool _isInitializing = false;

  Future<void> initialize(String courseId) async {
    if (courseId.isEmpty) return;

    _courseId = courseId;

    if (isClosed || _isInitializing || state.isPageReady) return;

    _isInitializing = true;

    try {
      emit(const EditCourseState(pageStatus: EditCoursePageStatus.loading));

      final (course, grade) = await (
        _getCourseByIdUseCase(courseId: courseId),
        _getActiveGradesUseCase(),
      ).wait;

      final courseResult = course;
      final gradesResult = grade;

      if (isClosed) return;

      final List<GradeEntity> grades = gradesResult.fold(
        (AppErrorModel _) => const <GradeEntity>[],
        (List<GradeEntity> grades) => grades,
      );

      courseResult.fold(
        (AppErrorModel error) => emit(
          EditCourseState(
            pageStatus: EditCoursePageStatus.failure,
            grades: List<GradeEntity>.unmodifiable(grades),
            pageError: error,
          ),
        ),
        (CourseEntity course) => emit(
          EditCourseState(
            pageStatus: EditCoursePageStatus.ready,
            course: course,
            grades: List<GradeEntity>.unmodifiable(grades),
            name: course.name,
            description: course.description,
            gradeId: course.gradeId,
            isFree: course.isFree,
            isPublished: course.isPublished,
            coverPreviewPath: course.imageUrl ?? '',
          ),
        ),
      );
    } finally {
      _isInitializing = false;
    }
  }

  Future<void> retry() async {
    final String? courseId = _courseId;

    if (courseId == null) return;

    await initialize(courseId);
  }

  void changeName(String value) {
    _updateForm((EditCourseState current) {
      return current.copyWith(name: value);
    });
  }

  void changeDescription(String value) {
    _updateForm((EditCourseState current) {
      return current.copyWith(description: value);
    });
  }

  void selectGrade(String gradeId) {
    _updateForm((EditCourseState current) {
      return current.copyWith(gradeId: gradeId.trim());
    });
  }

  void setFree(bool isFree) {
    _updateForm((EditCourseState current) {
      return current.copyWith(isFree: isFree);
    });
  }

  void setPublished(bool isPublished) {
    _updateForm((EditCourseState current) {
      return current.copyWith(isPublished: isPublished);
    });
  }

  void selectReplacementCover(CourseImageFile cover) {
    _updateForm((EditCourseState current) {
      return current.copyWith(
        replacementCover: cover,
        coverPreviewPath: cover.path ?? '',
        removeCurrentImage: false,
      );
    });
  }

  void removeCover() {
    if (state.replacementCover == null && state.course?.imageUrl == null) {
      return;
    }

    _updateForm((EditCourseState current) {
      return current.copyWith(
        clearReplacementCover: true,
        coverPreviewPath: '',
        removeCurrentImage: true,
      );
    });
  }

  bool get _canEditForm {
    return !isClosed && state.isPageReady && !state.isActionInProgress;
  }

  void _updateForm(EditCourseState Function(EditCourseState current) update) {
    if (!_canEditForm) return;

    final EditCourseState updatedState = update(state);

    emit(
      updatedState.copyWith(
        actionStatus: EditCourseActionStatus.idle,
        clearActionError: true,
      ),
    );
  }

  Future<bool> save() async {
    final EditCourseState currentState = state;

    if (isClosed || !currentState.canSave) return false;

    final CourseEntity currentCourse = currentState.course!;
    final bool removeExistingImage =
        currentState.removeCurrentImage &&
        currentState.replacementCover == null;

    final CourseEntity updatedCourse = currentCourse.copyWith(
      name: currentState.name.trim(),
      description: currentState.description.trim(),
      grade: currentState.gradeId.trim(),
      isFree: currentState.isFree,
      isPublished: currentState.isPublished,
      removeImage: removeExistingImage,
    );

    emit(
      currentState.copyWith(
        actionStatus: EditCourseActionStatus.saving,
        clearActionError: true,
      ),
    );

    final result = await _updateCourseUseCase(
      course: updatedCourse,
      image: currentState.replacementCover,
      removeCurrentImage: removeExistingImage,
    );

    if (isClosed) return false;

    return result.fold(
      (AppErrorModel error) {
        emit(
          state.copyWith(
            actionStatus: EditCourseActionStatus.saveFailure,
            actionError: error,
          ),
        );
        return false;
      },
      (_) {
        emit(
          state.copyWith(
            actionStatus: EditCourseActionStatus.saveSuccess,
            course: updatedCourse,
            clearReplacementCover: true,
            removeCurrentImage: false,
            coverPreviewPath: updatedCourse.imageUrl ?? '',
            clearActionError: true,
          ),
        );
        return true;
      },
    );
  }
}
