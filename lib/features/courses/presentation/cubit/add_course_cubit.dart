import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_image_file.dart';
import 'package:bta3_physia_admin/features/courses/domain/use_case/create_course_use_case.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'add_course_state.dart';

class AddCourseCubit extends Cubit<AddCourseState> {
  AddCourseCubit({
    required CreateCourseUseCase createCourseUseCase,
    required GetActiveGradesUseCase getActiveGradesUseCase,
  }) : _createCourseUseCase = createCourseUseCase,
       _getActiveGradesUseCase = getActiveGradesUseCase,
       super(const AddCourseState());

  final CreateCourseUseCase _createCourseUseCase;
  final GetActiveGradesUseCase _getActiveGradesUseCase;

  bool _isLoading = false;

  Future<void> load() async {
    if (isClosed || _isLoading || state.isPageReady) return;

    _isLoading = true;
    emit(
      state.copyWith(
        pageStatus: AddCoursePageStatus.loading,
        clearPageError: true,
      ),
    );

    final result = await _getActiveGradesUseCase();

    _isLoading = false;

    if (isClosed) return;

    result.fold(
      (AppErrorModel error) => emit(
        state.copyWith(
          pageStatus: AddCoursePageStatus.failure,
          pageError: error,
        ),
      ),
      (List<GradeEntity> grades) => emit(
        state.copyWith(
          pageStatus: AddCoursePageStatus.ready,
          grades: List<GradeEntity>.unmodifiable(grades),
          clearPageError: true,
        ),
      ),
    );
  }

  Future<void> retry() => load();

  void changeName(String value) {
    _updateForm((current) {
      return current.copyWith(name: value);
    });
  }

  void changeDescription(String value) {
    _updateForm((current) {
      return current.copyWith(description: value);
    });
  }

  void selectGrade(String gradeId) {
    _updateForm((current) {
      return current.copyWith(gradeId: gradeId.trim());
    });
  }

  void setFree(bool isFree) {
    _updateForm((current) {
      return current.copyWith(isFree: isFree);
    });
  }

  void setPublished(bool isPublished) {
    _updateForm((current) {
      return current.copyWith(isPublished: isPublished);
    });
  }

  void selectCover(CourseImageFile cover) {
    _updateForm((current) {
      return current.copyWith(
        selectedCover: cover,
        coverPreviewPath: cover.path,
      );
    });
  }

  void removeCover() {
    _updateForm((current) {
      return current.copyWith(
        clearSelectedCover: true,
        clearCoverPreview: true,
      );
    });
  }

  void _updateForm(AddCourseState Function(AddCourseState current) update) {
    if (isClosed || state.isSaving) return;

    final AddCourseState updatedState = update(state);

    emit(
      updatedState.copyWith(
        submissionStatus: AddCourseSubmissionStatus.idle,
        clearSubmissionError: true,
      ),
    );
  }

  Future<bool> createCourse() async {
    final AddCourseState currentState = state;

    if (isClosed || !currentState.canSubmit) return false;

    emit(
      currentState.copyWith(
        submissionStatus: AddCourseSubmissionStatus.loading,
        clearSubmissionError: true,
      ),
    );

    final CourseEntity course = CourseEntity(
      courseId: _generateCourseId(),
      lessonsId: const <String>[],
      studentsId: const <String>[],
      name: currentState.name.trim(),
      description: currentState.description.trim(),
      gradeId: currentState.gradeId.trim(),
      isPublished: currentState.isPublished,
      isDeleted: false,
      isFree: currentState.isFree,
    );

    final Either<AppErrorModel, Unit> result = await _createCourseUseCase(
      course: course,
      image: currentState.selectedCover,
    );

    if (isClosed) return false;

    return result.fold(
      (AppErrorModel error) {
        emit(
          state.copyWith(
            submissionStatus: AddCourseSubmissionStatus.failure,
            submissionError: error,
          ),
        );
        return false;
      },
      (_) {
        emit(
          state.copyWith(
            submissionStatus: AddCourseSubmissionStatus.success,
            clearSubmissionError: true,
          ),
        );
        return true;
      },
    );
  }

  String _generateCourseId() {
    final int timestamp = DateTime.now().toUtc().microsecondsSinceEpoch;

    return 'course_$timestamp';
  }
}
