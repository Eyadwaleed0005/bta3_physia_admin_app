import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/core/errors/handlers/firebase_error_handler.dart';
import 'package:dartz/dartz.dart';

import '../../domain/entities/live_session_entity.dart';
import '../../domain/repository/live_sessions_repository.dart';
import '../data_source/live_sessions_remote_data_source.dart';
import '../models/live_session_model.dart';

class LiveSessionsRepositoryImpl implements LiveSessionsRepository {
  const LiveSessionsRepositoryImpl({
    required LiveSessionsRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final LiveSessionsRemoteDataSource _remoteDataSource;

  @override
  Future<Either<AppErrorModel, List<LiveSessionEntity>>> getLiveSessions() {
    return _execute<List<LiveSessionEntity>>(() async {
      return _remoteDataSource.getLiveSessions();
    });
  }

  @override
  Future<Either<AppErrorModel, Unit>> saveLiveSession({
    required LiveSessionEntity liveSession,
  }) {
    return _execute<Unit>(() async {
      final model = LiveSessionModel.fromEntity(liveSession);

      await _remoteDataSource.saveLiveSession(liveSession: model);

      return unit;
    });
  }

  @override
  Future<Either<AppErrorModel, Unit>> deleteLiveSession({
    required String gradeId,
  }) {
    return _execute<Unit>(() async {
      await _remoteDataSource.deleteLiveSession(gradeId: gradeId);

      return unit;
    });
  }

  Future<Either<AppErrorModel, T>> _execute<T>(
    Future<T> Function() operation,
  ) async {
    try {
      final result = await operation();

      return Right(result);
    } catch (error) {
      return Left(FirebaseErrorHandler.handle(error));
    }
  }
}
