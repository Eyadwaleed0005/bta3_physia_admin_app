import 'package:bta3_physia_admin/features/lessons_quiz/data/models/lesson_quiz_model.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';
import 'package:equatable/equatable.dart';

class LessonDraft extends Equatable {
  const LessonDraft({
    this.title = '',
    this.description = '',
    this.videoUrl = '',
    this.coverAsset = '',
    this.memoName = '',
    this.memoPath = '',
    this.exam,
  });

  factory LessonDraft.fromLesson(LessonModel lesson) {
    return LessonDraft(
      title: lesson.title,
      description: lesson.description,
      videoUrl: lesson.videoUrl,
      coverAsset: lesson.coverAsset,
      memoName: lesson.memoName,
      memoPath: lesson.memoPath,
      exam: lesson.exam,
    );
  }

  final String title;
  final String description;
  final String videoUrl;
  final String coverAsset;
  final String memoName;
  final String memoPath;
  final LessonQuizModel? exam;

  bool get hasMemo => memoPath.trim().isNotEmpty;

  bool get hasExam => exam != null;

  bool get isValid => title.trim().isNotEmpty;

  bool get hasValidVideo => LessonModel.isValidYouTubeUrl(videoUrl);

  bool get hasCompleteExam => exam == null || exam!.isValid;

  int get questionsCount => exam?.questionsCount ?? 0;

  LessonModel toNewLesson({required String id, required LessonStatus status}) {
    return LessonModel(
      id: id,
      title: title.trim(),
      description: description.trim(),
      videoUrl: videoUrl.trim(),
      coverAsset: coverAsset,
      memoName: memoName,
      memoPath: memoPath,
      exam: exam,
      status: status,
    );
  }

  LessonModel applyTo(LessonModel lesson, {required LessonStatus status}) {
    return lesson.copyWith(
      title: title.trim(),
      description: description.trim(),
      videoUrl: videoUrl.trim(),
      coverAsset: coverAsset,
      memoName: memoName,
      memoPath: memoPath,
      exam: exam,
      clearExam: exam == null,
      status: status,
    );
  }

  LessonDraft copyWith({
    String? title,
    String? description,
    String? videoUrl,
    String? coverAsset,
    String? memoName,
    String? memoPath,
    bool clearMemo = false,
    LessonQuizModel? exam,
    bool clearExam = false,
  }) {
    return LessonDraft(
      title: title ?? this.title,
      description: description ?? this.description,
      videoUrl: videoUrl ?? this.videoUrl,
      coverAsset: coverAsset ?? this.coverAsset,
      memoName: clearMemo ? '' : (memoName ?? this.memoName),
      memoPath: clearMemo ? '' : (memoPath ?? this.memoPath),
      exam: clearExam ? null : (exam ?? this.exam),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    title,
    description,
    videoUrl,
    coverAsset,
    memoName,
    memoPath,
    exam,
  ];
}
