import 'package:bta3_physia_admin/core/firebase/firestore/firestore_fields.dart';

import '../../domain/entities/live_session_entity.dart';
import '../../domain/entities/meeting_type.dart';

class LiveSessionModel extends LiveSessionEntity {
  const LiveSessionModel({
    required super.title,
    required super.gradeId,
    required super.platformType,
    required super.meetingUrl,
  });

  factory LiveSessionModel.fromMap(Map<String, dynamic> map) {
    return LiveSessionModel(
      title: _readString(map[FirestoreFields.title]),
      gradeId: _readString(map[FirestoreFields.gradeId]),
      platformType: MeetingType.fromValue(
        _readString(map[FirestoreFields.platformType]),
      ),
      meetingUrl: _readString(map[FirestoreFields.meetingUrl]),
    );
  }

  factory LiveSessionModel.fromEntity(LiveSessionEntity entity) {
    return LiveSessionModel(
      title: entity.title,
      gradeId: entity.gradeId,
      platformType: entity.platformType,
      meetingUrl: entity.meetingUrl,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      FirestoreFields.title: title,
      FirestoreFields.gradeId: gradeId,
      FirestoreFields.platformType: platformType.value,
      FirestoreFields.meetingUrl: meetingUrl,
    };
  }

  static String _readString(dynamic value) {
    return value is String ? value.trim() : '';
  }
}
