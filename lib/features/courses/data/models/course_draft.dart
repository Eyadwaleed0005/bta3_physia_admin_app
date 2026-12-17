import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/grades/data/models/dummy_grades_data.dart';
import 'package:equatable/equatable.dart';

class CourseDraft extends Equatable {
  const CourseDraft({
    required this.title,
    required this.description,
    required this.coverAsset,
    required this.gradeId,
    this.access = CourseAccess.paid,
  });

  factory CourseDraft.fromCourse(CourseModel course) {
    return CourseDraft(
      title: course.title,
      description: course.description,
      coverAsset: course.coverAsset,
      gradeId: course.gradeId,
      access: course.access,
    );
  }

  factory CourseDraft.empty() {
    return const CourseDraft(
      title: '',
      description: '',
      coverAsset: '',
      gradeId: '',
    );
  }

  final String title;
  final String description;
  final String coverAsset;
  final String gradeId;
  final CourseAccess access;

  bool get isValid => title.trim().isNotEmpty && gradeId.trim().isNotEmpty;

  String get gradeLabel => gradeId.trim().isEmpty
      ? 'اختر الصف الدراسي'
      : DummyGradesData.nameOf(gradeId);

  String get accessLabel => access == CourseAccess.free ? 'مجاني' : 'مدفوع';

  CourseModel applyTo(CourseModel course) {
    return course.copyWith(
      title: title.trim(),
      description: description.trim(),
      coverAsset: coverAsset,
      gradeId: gradeId,
      access: access,
    );
  }

  bool hasChangesFrom(CourseModel course) {
    return this != CourseDraft.fromCourse(course);
  }

  CourseDraft copyWith({
    String? title,
    String? description,
    String? coverAsset,
    String? gradeId,
    CourseAccess? access,
  }) {
    return CourseDraft(
      title: title ?? this.title,
      description: description ?? this.description,
      coverAsset: coverAsset ?? this.coverAsset,
      gradeId: gradeId ?? this.gradeId,
      access: access ?? this.access,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    title,
    description,
    coverAsset,
    gradeId,
    access,
  ];
}
