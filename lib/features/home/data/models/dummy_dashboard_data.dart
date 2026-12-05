import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/data/models/dummy_courses_data.dart';
import 'package:dartz/dartz.dart';

import 'courses_overview_model.dart';
import 'students_overview_model.dart';

enum DummyHomeScenario { success, empty, failure }

/// The two sections of the dashboard load independently, so each one has its
/// own scenario switch to preview loading, empty, and failure in isolation.
const DummyHomeScenario kDummyStudentsOverviewScenario =
    DummyHomeScenario.success;

const DummyHomeScenario kDummyCoursesOverviewScenario =
    DummyHomeScenario.success;

abstract final class DummyDashboardData {
  const DummyDashboardData._();

  static const Duration simulatedLatency = Duration(milliseconds: 550);

  static const String adminDisplayName = 'مستر جمال محمد';

  static const AppErrorModel _studentsUnavailableError = AppErrorModel(
    code: 'students_overview_unavailable',
    message: 'حصل خطأ أثناء تحميل عدد الطلاب. حاول مرة أخرى.',
    type: AppErrorType.unknown,
    isRetryable: true,
  );

  static const AppErrorModel _coursesUnavailableError = AppErrorModel(
    code: 'courses_overview_unavailable',
    message: 'حصل خطأ أثناء تحميل اشتراكات الكورسات. حاول مرة أخرى.',
    type: AppErrorType.unknown,
    isRetryable: true,
  );

  static Future<Either<AppErrorModel, StudentsOverviewModel>>
  loadStudents() async {
    await Future<void>.delayed(simulatedLatency);

    return switch (kDummyStudentsOverviewScenario) {
      DummyHomeScenario.success =>
        const Right<AppErrorModel, StudentsOverviewModel>(
          StudentsOverviewModel(totalStudents: 1234),
        ),
      DummyHomeScenario.empty =>
        const Right<AppErrorModel, StudentsOverviewModel>(
          StudentsOverviewModel.empty,
        ),
      DummyHomeScenario.failure =>
        const Left<AppErrorModel, StudentsOverviewModel>(
          _studentsUnavailableError,
        ),
    };
  }

  static Future<Either<AppErrorModel, CoursesOverviewModel>>
  loadCourses() async {
    await Future<void>.delayed(simulatedLatency);

    return switch (kDummyCoursesOverviewScenario) {
      DummyHomeScenario.success => Right<AppErrorModel, CoursesOverviewModel>(
        _coursesFromStore(),
      ),
      DummyHomeScenario.empty => Right<AppErrorModel, CoursesOverviewModel>(
        CoursesOverviewModel(lastUpdatedAt: DateTime.now()),
      ),
      DummyHomeScenario.failure =>
        const Left<AppErrorModel, CoursesOverviewModel>(
          _coursesUnavailableError,
        ),
    };
  }

  /// The course comparison is derived from the shared courses store, so it
  /// always reflects the real number of paid-course subscribers.
  static CoursesOverviewModel _coursesFromStore() {
    final List<CourseModel> paidCourses =
        DummyCoursesData.courses
            .where((CourseModel course) => course.isPaid)
            .toList(growable: false)
          ..sort(
            (CourseModel a, CourseModel b) =>
                b.subscriberCount.compareTo(a.subscriberCount),
          );

    final bool hasComparison = paidCourses.length >= 2;

    return CoursesOverviewModel(
      mostSubscribed: hasComparison ? _toSubscription(paidCourses.first) : null,
      leastSubscribed: hasComparison ? _toSubscription(paidCourses.last) : null,
      lastUpdatedAt: DateTime.now(),
    );
  }

  static CourseSubscription _toSubscription(CourseModel course) {
    return CourseSubscription(
      courseId: course.id,
      title: course.title,
      subscribers: course.subscriberCount,
    );
  }
}
