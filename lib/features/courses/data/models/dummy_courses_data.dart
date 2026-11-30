import 'package:bta3_physia_admin/app/routes/app_images_routes.dart';
import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import 'course_model.dart';

enum DummyCoursesScenario { success, empty, failure }

const DummyCoursesScenario kDummyCoursesScenario = DummyCoursesScenario.success;

abstract final class DummyCoursesData {
  const DummyCoursesData._();

  static const Duration simulatedLatency = Duration(milliseconds: 550);

  static const AppErrorModel _unavailableError = AppErrorModel(
    code: 'courses_unavailable',
    message: 'تعذّر تحميل الكورسات. تأكد من الاتصال بالإنترنت وأعد المحاولة.',
    type: AppErrorType.unknown,
    isRetryable: true,
  );

  static const AppErrorModel _notFoundError = AppErrorModel(
    code: 'course_not_found',
    message: 'تعذّر العثور على بيانات الكورس. ارجع إلى القائمة وحاول مرة أخرى.',
    type: AppErrorType.notFound,
    isRetryable: false,
  );

  static List<CourseModel>? _coursesCache;

  static List<CourseModel> get _courses => _coursesCache ??= _buildCourses();

  static List<CourseModel> get courses =>
      List<CourseModel>.unmodifiable(_courses);

  static Future<Either<AppErrorModel, List<CourseModel>>> load() async {
    await Future<void>.delayed(simulatedLatency);

    return switch (kDummyCoursesScenario) {
      DummyCoursesScenario.success => Right<AppErrorModel, List<CourseModel>>(
        List<CourseModel>.of(_courses),
      ),
      DummyCoursesScenario.empty =>
        const Right<AppErrorModel, List<CourseModel>>(<CourseModel>[]),
      DummyCoursesScenario.failure =>
        const Left<AppErrorModel, List<CourseModel>>(_unavailableError),
    };
  }

  static Future<Either<AppErrorModel, CourseModel>> loadCourse(
    String courseId,
  ) async {
    await Future<void>.delayed(simulatedLatency);

    if (kDummyCoursesScenario == DummyCoursesScenario.failure) {
      return const Left<AppErrorModel, CourseModel>(_unavailableError);
    }

    final CourseModel? course = findById(courseId);

    if (course == null) {
      return const Left<AppErrorModel, CourseModel>(_notFoundError);
    }

    return Right<AppErrorModel, CourseModel>(course);
  }

  static CourseModel? findById(String courseId) {
    for (final CourseModel course in _courses) {
      if (course.id == courseId) return course;
    }

    return null;
  }

  static Future<Either<AppErrorModel, CourseModel>> save(
    CourseModel course,
  ) async {
    await Future<void>.delayed(simulatedLatency);

    if (kDummyCoursesScenario == DummyCoursesScenario.failure) {
      return const Left<AppErrorModel, CourseModel>(_unavailableError);
    }

    final int index = _courses.indexWhere(
      (CourseModel item) => item.id == course.id,
    );

    if (index == -1) {
      _courses.add(course);
    } else {
      _courses[index] = course;
    }

    return Right<AppErrorModel, CourseModel>(course);
  }

  static Future<Either<AppErrorModel, Unit>> delete(String courseId) async {
    await Future<void>.delayed(simulatedLatency);

    if (kDummyCoursesScenario == DummyCoursesScenario.failure) {
      return const Left<AppErrorModel, Unit>(_unavailableError);
    }

    _courses.removeWhere((CourseModel course) => course.id == courseId);

    return const Right<AppErrorModel, Unit>(unit);
  }

  static List<CourseModel> _buildCourses() {
    final String cover = AppImage().courseBanner;

    return <CourseModel>[
      CourseModel(
        id: 'course_1',
        title: 'الحركة في خط مستقيم',
        description:
            'شرح قوانين الحركة وتطبيقاتها مع تدريبات على السرعة والتسارع.',
        gradeId: 'secondary_3',
        coverAsset: cover,
        access: CourseAccess.paid,
        subscribers: const <CourseSubscriberModel>[
          CourseSubscriberModel(
            studentId: 'student_1',
            name: 'نور أحمد',
            email: 'nour@example.com',
            gradeId: 'secondary_3',
            isBlocked: true,
          ),
          CourseSubscriberModel(
            studentId: 'student_7',
            name: 'لينا طارق',
            email: 'lina@example.com',
            gradeId: 'secondary_3',
          ),
        ],
      ),
      CourseModel(
        id: 'course_2',
        title: 'أساسيات الفيزياء',
        description:
            'مقدمة في القياس والحركة والقوى لطلاب الصف الثالث الثانوي.',
        gradeId: 'secondary_3',
        coverAsset: cover,
        access: CourseAccess.free,
      ),
      CourseModel(
        id: 'course_3',
        title: 'القياس والأخطاء',
        description: 'شرح أدوات القياس وأنواع الأخطاء وتطبيقاتها العملية.',
        gradeId: 'secondary_2',
        coverAsset: cover,
        access: CourseAccess.paid,
      ),
      CourseModel(
        id: 'course_4',
        title: 'الحركة الدورانية',
        description:
            'الحركة الدورانية والسرعة الزاوية والعزم مع تدريبات متنوعة.',
        gradeId: 'secondary_1',
        coverAsset: cover,
        access: CourseAccess.paid,
        subscribers: const <CourseSubscriberModel>[
          CourseSubscriberModel(
            studentId: 'student_3',
            name: 'مريم أحمد',
            email: 'mariam@example.com',
            gradeId: 'secondary_1',
            isBlocked: true,
          ),
          CourseSubscriberModel(
            studentId: 'student_6',
            name: 'آدم يوسف',
            email: 'adam@example.com',
            gradeId: 'secondary_1',
          ),
        ],
      ),
    ];
  }
}
