import 'package:bta3_physia_admin/features/grades/data/models/dummy_grades_data.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';
import 'package:equatable/equatable.dart';

enum CourseAccess { free, paid }

class CourseSubscriberModel extends Equatable {
  const CourseSubscriberModel({
    required this.studentId,
    required this.name,
    required this.email,
    required this.gradeId,
    this.isBlocked = false,
  });

  final String studentId;
  final String name;
  final String email;
  final String gradeId;
  final bool isBlocked;

  String get gradeLabel => DummyGradesData.nameOf(gradeId);

  String get statusLabel => isBlocked ? 'اشتراك ممنوع' : 'اشتراك مفعل';

  CourseSubscriberModel copyWith({bool? isBlocked}) {
    return CourseSubscriberModel(
      studentId: studentId,
      name: name,
      email: email,
      gradeId: gradeId,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    studentId,
    name,
    email,
    gradeId,
    isBlocked,
  ];
}

class CourseModel extends Equatable {
  const CourseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.gradeId,
    required this.coverAsset,
    this.access = CourseAccess.paid,
    this.subscribers = const <CourseSubscriberModel>[],
    this.lessons = const <LessonModel>[],
  });

  final String id;
  final String title;
  final String description;
  final String gradeId;
  final String coverAsset;
  final CourseAccess access;
  final List<CourseSubscriberModel> subscribers;
  final List<LessonModel> lessons;

  String get gradeLabel => DummyGradesData.nameOf(gradeId);

  bool get isFree => access == CourseAccess.free;

  bool get isPaid => access == CourseAccess.paid;

  int get subscriberCount => subscribers.length;

  int get lessonCount => lessons.length;

  bool get hasLessons => lessons.isNotEmpty;

  String get accessLabel => isFree ? 'مجاني' : 'مدفوع';

  CourseModel copyWith({
    String? title,
    String? description,
    String? gradeId,
    String? coverAsset,
    CourseAccess? access,
    List<CourseSubscriberModel>? subscribers,
    List<LessonModel>? lessons,
  }) {
    return CourseModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      gradeId: gradeId ?? this.gradeId,
      coverAsset: coverAsset ?? this.coverAsset,
      access: access ?? this.access,
      subscribers: subscribers ?? this.subscribers,
      lessons: lessons ?? this.lessons,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    title,
    description,
    gradeId,
    coverAsset,
    access,
    subscribers,
    lessons,
  ];
}
