import 'package:bta3_physia_admin/core/helper/app_date_time_formatter.dart';
import 'package:bta3_physia_admin/core/helper/arabic_numbers_helper.dart';

class StudentResultEntity {
  const StudentResultEntity({
    required this.resultId,
    required this.examId,
    required this.examName,
    required this.score,
    required this.totalScore,
    this.submittedAt,
  });

  final String resultId;
  final String examId;
  final String examName;
  final int score;
  final int totalScore;
  final DateTime? submittedAt;

  String get title => examName.trim().isEmpty ? 'امتحان غير متاح' : examName;

  String get scoreLabel {
    return '${toArabicNumbers(score)} / ${toArabicNumbers(totalScore)}';
  }

  String? get dateLabel {
    final DateTime? submitted = submittedAt;

    return submitted == null
        ? null
        : AppDateTimeFormatter.formatDate(submitted);
  }
}
