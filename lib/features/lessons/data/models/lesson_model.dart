import 'package:bta3_physia_admin/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/data/models/lesson_quiz_model.dart';
import 'package:equatable/equatable.dart';

enum LessonStatus { unpublished, published }

class LessonModel extends Equatable {
  const LessonModel({
    required this.id,
    required this.title,
    this.description = '',
    this.videoUrl = '',
    this.coverAsset = '',
    this.memoName = '',
    this.memoPath = '',
    this.exam,
    this.status = LessonStatus.published,
  });

  final String id;
  final String title;
  final String description;
  final String videoUrl;
  final String coverAsset;
  final String memoName;
  final String memoPath;
  final LessonQuizModel? exam;
  final LessonStatus status;

  static String countLabel(int count) {
    if (count == 0) return 'لا توجد حصص';
    if (count == 1) return 'حصة واحدة';
    if (count == 2) return 'حصتان';

    return '${toArabicNumbers(count)} حصص';
  }

  bool get isPublished => status == LessonStatus.published;

  bool get hasCover => coverAsset.trim().isNotEmpty;

  bool get hasMemo => memoPath.trim().isNotEmpty;

  bool get hasExam => exam != null;

  bool get hasUrl => videoUrl.trim().isNotEmpty;

  int get questionsCount => exam?.questionsCount ?? 0;

  String get examLabel {
    if (!hasExam) return 'لم تتم إضافة امتحان';

    return LessonQuizModel.countLabel(exam!.questionsCount);
  }

  static bool isValidYouTubeUrl(String value) {
    final Uri? uri = Uri.tryParse(value.trim());

    if (uri == null || !uri.hasScheme) return false;
    if (uri.scheme != 'http' && uri.scheme != 'https') return false;

    final String host = uri.host.toLowerCase();
    final bool isYouTubeHost =
        host == 'youtu.be' ||
        host == 'youtube.com' ||
        host.endsWith('.youtube.com');

    if (!isYouTubeHost) return false;

    if (host == 'youtu.be') {
      return uri.pathSegments.isNotEmpty && uri.pathSegments.first.isNotEmpty;
    }

    if ((uri.queryParameters['v'] ?? '').trim().isNotEmpty) return true;

    return uri.pathSegments.any((String segment) {
      return segment == 'embed' || segment == 'shorts' || segment == 'live';
    });
  }

  LessonModel copyWith({
    String? title,
    String? description,
    String? videoUrl,
    String? coverAsset,
    String? memoName,
    String? memoPath,
    LessonQuizModel? exam,
    bool clearExam = false,
    LessonStatus? status,
  }) {
    return LessonModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      videoUrl: videoUrl ?? this.videoUrl,
      coverAsset: coverAsset ?? this.coverAsset,
      memoName: memoName ?? this.memoName,
      memoPath: memoPath ?? this.memoPath,
      exam: clearExam ? null : (exam ?? this.exam),
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    title,
    description,
    videoUrl,
    coverAsset,
    memoName,
    memoPath,
    exam,
    status,
  ];
}
