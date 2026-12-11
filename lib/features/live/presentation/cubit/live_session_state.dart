import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/live/domain/entities/live_session_entity.dart';
import 'package:equatable/equatable.dart';

enum LiveSessionStatus {
  initial,
  loading,
  empty,
  loaded,
  saving,
  saveSuccess,
  deleting,
  deleteSuccess,
  failure,
}

class LiveSessionState extends Equatable {
  const LiveSessionState({
    this.livesessionStatus = LiveSessionStatus.initial,
    this.grades = const [],
    this.isGradesLoading = false,
    this.gradesErrorMessage,
    this.liveSession,
    this.errorModel,
  });

  final LiveSessionStatus livesessionStatus;
  final List<GradeEntity> grades;
  final bool isGradesLoading;
  final String? gradesErrorMessage;
  final LiveSessionEntity? liveSession;
  final AppErrorModel? errorModel;

  bool get isLoading {
    return livesessionStatus == LiveSessionStatus.loading;
  }

  bool get isSaving {
    return livesessionStatus == LiveSessionStatus.saving;
  }

  bool get isDeleting {
    return livesessionStatus == LiveSessionStatus.deleting;
  }

  bool get isBusy {
    return isLoading || isSaving || isDeleting;
  }

  bool get hasLiveSession {
    return liveSession != null;
  }

  GradeEntity? gradeById(String? gradeId) {
    if (gradeId == null) return null;

    for (final GradeEntity grade in grades) {
      if (grade.gradeId == gradeId) return grade;
    }

    return null;
  }

  LiveSessionState copyWith({
    LiveSessionStatus? status,
    List<GradeEntity>? grades,
    bool? isGradesLoading,
    LiveSessionEntity? liveSession,
    bool clearLiveSession = false,
    AppErrorModel? errorModel,
    bool clearError = false,
    String? gradesErrorMessage,
    bool clearGradesError = false,
  }) {
    return LiveSessionState(
      livesessionStatus: status ?? livesessionStatus,
      grades: grades ?? this.grades,
      isGradesLoading: isGradesLoading ?? this.isGradesLoading,
      liveSession: clearLiveSession ? null : liveSession ?? this.liveSession,
      errorModel: clearError ? null : errorModel ?? this.errorModel,
      gradesErrorMessage: clearGradesError
          ? null
          : gradesErrorMessage ?? this.gradesErrorMessage,
    );
  }

  @override
  List<Object?> get props => [
    livesessionStatus,
    grades,
    isGradesLoading,
    liveSession,
    errorModel,
    gradesErrorMessage,
  ];
}
