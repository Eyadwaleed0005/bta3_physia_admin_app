import 'package:equatable/equatable.dart';

class CoursesOverviewModel extends Equatable {
  const CoursesOverviewModel({
    this.mostSubscribed,
    this.leastSubscribed,
    this.lastUpdatedAt,
  });

  final CourseSubscription? mostSubscribed;
  final CourseSubscription? leastSubscribed;
  final DateTime? lastUpdatedAt;

  bool get hasComparisons => mostSubscribed != null && leastSubscribed != null;

  @override
  List<Object?> get props => [mostSubscribed, leastSubscribed, lastUpdatedAt];
}

class CourseSubscription extends Equatable {
  const CourseSubscription({
    required this.title,
    this.courseId,
    this.subscribers,
  });

  final String title;
  final String? courseId;
  final int? subscribers;

  @override
  List<Object?> get props => [title, courseId, subscribers];
}
