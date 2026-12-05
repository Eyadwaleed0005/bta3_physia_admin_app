import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/core/errors/exceptions/firebase_remote_exception.dart';
import 'package:bta3_physia_admin/features/grades/data/data_sources/grades_remote_data_source.dart';
import 'package:bta3_physia_admin/features/grades/data/models/grade_model.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/repositories/grades_repository.dart';
import 'package:dartz/dartz.dart';

class GradesRepositoryImpl implements GradesRepository {
  final GradesRemoteDataSource _remoteDataSource;

  const GradesRepositoryImpl({required GradesRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  @override
  Future<Either<AppErrorModel, List<GradeEntity>>> getGrades() {
    return _getGrades(_remoteDataSource.getGrades);
  }

  @override
  Future<Either<AppErrorModel, List<GradeEntity>>> getActiveGrades() {
    return _getGrades(_remoteDataSource.getActiveGrades);
  }

  @override
  Future<Either<AppErrorModel, List<GradeEntity>>> getInactiveGrades() {
    return _getGrades(_remoteDataSource.getInactiveGrades);
  }

  Future<Either<AppErrorModel, List<GradeEntity>>> _getGrades(
    Future<List<GradeModel>> Function() loader,
  ) async {
    try {
      final grades = await loader();

      return Right(List<GradeEntity>.from(grades));
    } on FirebaseRemoteException catch (error) {
      return Left(error.errorModel);
    }
  }

  @override
  Future<Either<AppErrorModel, void>> addGrade({
    required String name,
    required int displayOrder,
  }) async {
    try {
      final res = await _remoteDataSource.addGrade(
        name: name,
        displayOrder: displayOrder,
      );

      return Right(res);
    } on FirebaseRemoteException catch (error) {
      return Left(error.errorModel);
    }
  }

  @override
  Future<Either<AppErrorModel, void>> renameGrade({
    required String gradeId,
    required String name,
  }) async {
    try {
      final res = await _remoteDataSource.renameGrade(
        gradeId: gradeId,
        name: name,
      );

      return Right(res);
    } on FirebaseRemoteException catch (error) {
      return Left(error.errorModel);
    }
  }

  @override
  Future<Either<AppErrorModel, void>> setGradeActive({
    required String gradeId,
    required bool isActive,
  }) async {
    try {
      final res = await _remoteDataSource.setGradeActive(
        gradeId: gradeId,
        isActive: isActive,
      );

      return Right(res);
    } on FirebaseRemoteException catch (error) {
      return Left(error.errorModel);
    }
  }
}
