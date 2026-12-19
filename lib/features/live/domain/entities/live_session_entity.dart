import 'meeting_type.dart';

class LiveSessionEntity {
  const LiveSessionEntity({
    required this.title,
    required this.gradeId,
    required this.platformType,
    required this.meetingUrl,
  });

  final String title;
  final String gradeId;
  final MeetingType platformType;
  final String meetingUrl;
}
