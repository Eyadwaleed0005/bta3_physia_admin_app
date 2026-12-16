import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import 'students_overview_model.dart';

enum DummyHomeScenario { success, empty, failure }

const DummyHomeScenario kDummyStudentsOverviewScenario =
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
}
