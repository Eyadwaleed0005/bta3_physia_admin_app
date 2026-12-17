class CourseEntity {
  const CourseEntity({
    required this.courseId,
    required this.lessonsId,
    required this.studentsId,
    required this.name,
    required this.description,
    required this.isPublished,
    required this.gradeId,
    this.imageUrl,
    this.imageStoragePath,
    required this.isDeleted,
    required this.isFree,
  });

  final String courseId;
  final List<String> lessonsId;
  final List<String> studentsId; // depend on if course isPaid
  final String name;
  final String description;
  final String gradeId;
  final String? imageUrl;
  final String? imageStoragePath;
  final bool isFree;
  final bool isPublished;
  final bool isDeleted;

  int get lessonCount => lessonsId.length;

  int get subscriberCount => studentsId.length;

  bool get hasLessons => lessonsId.isNotEmpty;

  bool get isPaid => !isFree;

  CourseEntity copyWith({
    String? courseId,
    List<String>? lessonsId,
    List<String>? studentsId,
    String? name,
    String? description,
    String? grade,
    String? imageUrl,
    String? imageStoragePath,
    bool? isPublished,
    bool? isFree,
    bool? isDeleted,
    bool removeImage = false,
  }) {
    return CourseEntity(
      courseId: courseId ?? this.courseId,
      lessonsId: lessonsId ?? this.lessonsId,
      studentsId: studentsId ?? this.studentsId,
      name: name ?? this.name,
      description: description ?? this.description,
      gradeId: grade ?? this.gradeId,
      isPublished: isPublished ?? this.isPublished,
      isDeleted: isDeleted ?? this.isDeleted,
      isFree: isFree ?? this.isFree,
      imageUrl: removeImage ? null : imageUrl ?? this.imageUrl,
      imageStoragePath: removeImage
          ? null
          : imageStoragePath ?? this.imageStoragePath,
    );
  }
}
