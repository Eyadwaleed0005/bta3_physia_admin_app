import 'dart:async';

import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/add_grade_use_case.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/rename_grade_use_case.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/set_grade_active_use_case.dart';
import 'package:bta3_physia_admin/features/grades/domain/use_cases/get_grades_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'grades_state.dart';

class GradesCubit extends Cubit<GradesState> {
  final GetGradesUseCase _getGradesUseCase;
  final AddGradeUseCase _addGradeUseCase;
  final RenameGradeUseCase _renameGradeUseCase;
  final SetGradeActiveUseCase _setGradeActiveUseCase;

  GradesCubit({
    required GetGradesUseCase getGradesUseCase,
    required AddGradeUseCase addGradeUseCase,
    required RenameGradeUseCase renameGradeUseCase,
    required SetGradeActiveUseCase setGradeActiveUseCase,
  }) : _getGradesUseCase = getGradesUseCase,
       _addGradeUseCase = addGradeUseCase,
       _renameGradeUseCase = renameGradeUseCase,
       _setGradeActiveUseCase = setGradeActiveUseCase,
       super(const GradesState());

  Future<void> load() async {
    await _getGrade();
  }

  Future<void> refresh() async {
    await _getGrade();
  }

  Future<bool> addGrade(String name) async {
    if (isClosed) return false;

    final Either<AppErrorModel, void> result = await _addGradeUseCase(
      name: name,
      displayOrder: _nextDisplayOrder,
    );

    if (isClosed) return false;

    return result.fold((AppErrorModel error) {
      _emitWriteFailure(error);
      return false;
    }, (r) => true);
  }

  Future<bool> renameGrade(String gradeId, String name) async {
    if (isClosed) return false;

    final Either<AppErrorModel, void> result = await _renameGradeUseCase(
      gradeId: gradeId,
      name: name,
    );

    if (isClosed) return false;

    return result.fold((AppErrorModel error) {
      _emitWriteFailure(error);
      return false;
    }, (r) => true);
  }

  Future<bool> setGradeActive(String gradeId, bool isActive) async {
    if (isClosed) return false;

    final Either<AppErrorModel, void> result = await _setGradeActiveUseCase(
      gradeId: gradeId,
      isActive: isActive,
    );

    if (isClosed) return false;

    return result.fold((AppErrorModel error) {
      _emitWriteFailure(error);
      return false;
    }, (r) => true);
  }

  bool isNameTaken(String name, {String? excludeId}) {
    final String normalizedName = name.trim().toLowerCase();

    if (normalizedName.isEmpty) return false;

    for (final GradeEntity grade in state.grades) {
      if (grade.gradeId == excludeId) continue;

      if (grade.name.trim().toLowerCase() == normalizedName) return true;
    }

    return false;
  }

  Future<void> _getGrade() async {
    emit(state.copyWith(status: GradesStatus.loading));
    final Either<AppErrorModel, List<GradeEntity>> result =
        await _getGradesUseCase();
    _onGrades(result);
  }

  void _onGrades(Either<AppErrorModel, List<GradeEntity>> result) {
    if (isClosed) return;

    result.fold(
      (AppErrorModel error) => emit(
        state.copyWith(
          status: state.hasGrades ? GradesStatus.success : GradesStatus.failure,
          errorMessage: error.message,
        ),
      ),
      (List<GradeEntity> grades) => emit(
        state.copyWith(
          status: grades.isEmpty ? GradesStatus.empty : GradesStatus.success,
          grades: grades,
        ),
      ),
    );
  }

  void _emitWriteFailure(AppErrorModel error) {
    emit(
      state.copyWith(
        status: state.hasGrades ? GradesStatus.success : GradesStatus.failure,
        isRefreshing: false,
        errorMessage: error.message,
      ),
    );
  }

  int get _nextDisplayOrder {
    int highestOrder = 0;

    for (final GradeEntity grade in state.grades) {
      if (grade.displayOrder > highestOrder) {
        highestOrder = grade.displayOrder;
      }
    }

    return highestOrder + 1;
  }
}
