import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:equatable/equatable.dart';

import '../../data/models/live_stream_model.dart';

enum LiveStatus { loading, current, empty, failure }

class LiveState extends Equatable {
  const LiveState({
    this.status = LiveStatus.loading,
    this.grades = const <GradeEntity>[],
    this.isGradesLoading = false,
    this.gradesErrorMessage,
    this.live,
    this.errorMessage,
  });

  final LiveStatus status;
  final List<GradeEntity> grades;
  final bool isGradesLoading;
  final String? gradesErrorMessage;
  final LiveStreamModel? live;
  final String? errorMessage;

  bool get hasLive => live != null;

  GradeEntity? gradeById(String? gradeId) {
    if (gradeId == null) return null;

    for (final GradeEntity grade in grades) {
      if (grade.gradeId == gradeId) return grade;
    }

    return null;
  }

  String? gradeNameOf(String? gradeId) => gradeById(gradeId)?.name;

  LiveState copyWith({
    LiveStatus? status,
    LiveStreamModel? live,
    bool clearLive = false,
    List<GradeEntity>? grades,
    bool? isGradesLoading,
    String? gradesErrorMessage,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LiveState(
      status: status ?? this.status,
      live: clearLive ? null : (live ?? this.live),
      grades: grades ?? this.grades,
      isGradesLoading: isGradesLoading ?? this.isGradesLoading,
      gradesErrorMessage: gradesErrorMessage ?? this.gradesErrorMessage,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    live,
    grades,
    isGradesLoading,
    gradesErrorMessage,
    errorMessage,
  ];
}
