import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/data/models/dummy_courses_data.dart';
import 'package:dartz/dartz.dart';

import 'dashboard_overview_model.dart';

enum DummyHomeScenario { success, empty, failure }

const DummyHomeScenario kDummyHomeScenario = DummyHomeScenario.success;

abstract final class DummyDashboardData {
  const DummyDashboardData._();

  static const Duration simulatedLatency = Duration(milliseconds: 550);

  static const String adminDisplayName = 'مستر جمال محمد';

  static const AppErrorModel _unavailableError = AppErrorModel(
    code: 'dashboard_unavailable',
    message: 'حصل خطأ أثناء تحميل بيانات الطلاب والكورسات. حاول مرة أخرى.',
    type: AppErrorType.unknown,
    isRetryable: true,
  );

  static Future<Either<AppErrorModel, DashboardOverviewModel>> load() async {
    await Future<void>.delayed(simulatedLatency);

    switch (kDummyHomeScenario) {
      case DummyHomeScenario.success:
        return Right(_successOverview());
      case DummyHomeScenario.empty:
        return Right(_emptyOverview());
      case DummyHomeScenario.failure:
        return const Left<AppErrorModel, DashboardOverviewModel>(
          _unavailableError,
        );
    }
  }

  static DashboardOverviewModel _successOverview() {
    // The course comparison is derived from the shared courses store, so it
    // always reflects the real number of paid-course subscribers.
    final List<CourseModel> paidCourses =
        DummyCoursesData.courses
            .where((CourseModel course) => course.isPaid)
            .toList(growable: false)
          ..sort(
            (CourseModel a, CourseModel b) =>
                b.subscriberCount.compareTo(a.subscriberCount),
          );

    final bool hasComparison = paidCourses.length >= 2;

    return DashboardOverviewModel(
      totalStudents: 1234,
      includesProvisionedAccounts: true,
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

  static DashboardOverviewModel _emptyOverview() {
    return DashboardOverviewModel(
      totalStudents: 0,
      includesProvisionedAccounts: true,
      lastUpdatedAt: DateTime.now(),
    );
  }
}
