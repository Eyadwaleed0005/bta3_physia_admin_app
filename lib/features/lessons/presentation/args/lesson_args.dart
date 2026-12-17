class LessonsScreenArgs {
  const LessonsScreenArgs({required this.courseId, required this.courseTitle});

  final String courseId;
  final String courseTitle;
}

class LessonDataScreenArgs {
  const LessonDataScreenArgs({
    required this.courseId,
    required this.courseTitle,
    this.lessonId,
  });

  final String courseId;
  final String courseTitle;
  final String? lessonId;

  bool get isEditing {
    return lessonId != null;
  }
}
