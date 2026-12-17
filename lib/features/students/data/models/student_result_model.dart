import 'package:bta3_physia_admin/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_result_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StudentResultModel extends StudentResultEntity {
  const StudentResultModel({
    required super.resultId,
    required super.examId,
    required super.examName,
    required super.score,
    required super.totalScore,
    required super.submittedAt,
    required this.gradeId,
    required this.isSubmitted,
    required this.startedAt,
  });

  final String gradeId;
  final bool isSubmitted;
  final DateTime startedAt;

  factory StudentResultModel.fromMap({
    required String resultId,
    required Map<String, dynamic> map,
  }) {
    final int? score = _readNullableInt(
      map[FirestoreFields.score] ?? map[FirestoreFields.studentScore],
    );
    final DateTime? submittedAt = _readDateTime(
      map[FirestoreFields.submittedAt],
    );

    return StudentResultModel(
      resultId: resultId,
      examId: _readString(map[FirestoreFields.examId]),
      examName: '',
      score: score ?? 0,
      totalScore: _readInt(map[FirestoreFields.totalScore]),
      submittedAt: submittedAt,
      gradeId: _readString(map[FirestoreFields.gradeId]),
      isSubmitted: _isSubmitted(
        rawStatus: map[FirestoreFields.resultStatus],
        score: score,
        submittedAt: submittedAt,
      ),
      startedAt:
          _readDateTime(map[FirestoreFields.startedAt]) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  StudentResultModel copyWith({String? examName}) {
    return StudentResultModel(
      resultId: resultId,
      examId: examId,
      examName: examName ?? this.examName,
      score: score,
      totalScore: totalScore,
      submittedAt: submittedAt,
      gradeId: gradeId,
      isSubmitted: isSubmitted,
      startedAt: startedAt,
    );
  }

  StudentResultEntity toEntity() {
    return StudentResultEntity(
      resultId: resultId,
      examId: examId,
      examName: examName,
      score: score,
      totalScore: totalScore,
      submittedAt: submittedAt,
    );
  }

  static bool _isSubmitted({
    required dynamic rawStatus,
    required int? score,
    required DateTime? submittedAt,
  }) {
    final String normalizedStatus =
        rawStatus?.toString().trim().toLowerCase() ?? '';

    return normalizedStatus == 'submitted' ||
        submittedAt != null ||
        score != null;
  }

  static String _readString(dynamic value) {
    return value is String ? value.trim() : '';
  }

  static int _readInt(dynamic value) {
    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int? _readNullableInt(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value.toString());
  }

  static DateTime? _readDateTime(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    if (value is String) {
      return DateTime.tryParse(value);
    }

    return null;
  }
}
