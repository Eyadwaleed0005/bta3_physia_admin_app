import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:equatable/equatable.dart';

enum CourseDetailsStatus { loading, success, failure }

class CourseDetailsState extends Equatable {
  const CourseDetailsState({
    this.status = CourseDetailsStatus.loading,
    this.course,
    this.grades = const <GradeEntity>[],
    this.errorMessage,
    this.isDeleting = false,
  });

  final CourseDetailsStatus status;
  final CourseEntity? course;
  final List<GradeEntity> grades;
  final String? errorMessage;
  final bool isDeleting;

  bool get hasCourse => course != null;

  int get lessonCount => course?.lessonCount ?? 0;

  int get subscriberCount => course?.subscriberCount ?? 0;

  String get gradeLabel {
    final CourseEntity? currentCourse = course;

    if (currentCourse == null) return 'الصف الدراسي';

    final String gradeId = currentCourse.gradeId.trim();

    for (final GradeEntity grade in grades) {
      if (grade.gradeId == gradeId) {
        return grade.name;
      }
    }

    return 'الصف الدراسي';
  }

  CourseDetailsState copyWith({
    CourseDetailsStatus? status,
    CourseEntity? course,
    bool clearCourse = false,
    List<GradeEntity>? grades,
    String? errorMessage,
    bool clearError = false,
    bool? isDeleting,
  }) {
    return CourseDetailsState(
      status: status ?? this.status,
      course: clearCourse ? null : (course ?? this.course),
      grades: grades ?? this.grades,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isDeleting: isDeleting ?? this.isDeleting,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    course,
    grades,
    errorMessage,
    isDeleting,
  ];
}
