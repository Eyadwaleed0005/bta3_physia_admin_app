import 'dart:async';

import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/exams/domain/entities/exam_draft_entity.dart';
import 'package:bta3_physia_admin/features/exams/domain/entities/exam_entity.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/add_exam_state.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_active_grades_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddExamCubit extends Cubit<AddExamState> {
  AddExamCubit({required GetActiveGradesUseCase getActiveGradesUseCase})
    : _getActiveGradesUseCase = getActiveGradesUseCase,
      super(const AddExamLoading());

  final GetActiveGradesUseCase _getActiveGradesUseCase;

  Future<void> loadGrades() async {
    if (isClosed) return;
    emit(const AddExamLoading());

    final grades = await _getActiveGradesUseCase();
    _handleGradesResult(grades);
  }

  ExamDraftEntity createDraft({
    required String examName,
    required String gradeId,
    required int durationMinutes,
    required bool isPublished,
  }) {
    return ExamDraftEntity(
      examName: examName.trim(),
      gradeId: gradeId.trim(),
      durationMinutes: durationMinutes,
      status: isPublished ? ExamStatus.published : ExamStatus.unpublished,
    );
  }

  Future<void> retry() {
    return loadGrades();
  }

  void _handleGradesResult(
    Either<AppErrorModel, List<GradeEntity>> result,
  ) async {
    result.fold(
      (error) {
        emit(AddExamError(error: error));
      },
      (grades) {
        if (grades.isEmpty) {
          emit(const AddExamEmpty());
          return;
        }

        emit(AddExamSuccess(grades: List<GradeEntity>.unmodifiable(grades)));
      },
    );
  }
}
