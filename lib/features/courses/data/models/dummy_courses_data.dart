import 'package:bta3_physia_admin/app/routes/app_images_routes.dart';
import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/dummy_lessons_data.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';
import 'package:dartz/dartz.dart';

import 'course_draft.dart';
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

  static const AppErrorModel _lessonNotFoundError = AppErrorModel(
    code: 'lesson_not_found',
    message:
        'تعذّر العثور على بيانات الحصة. ارجع إلى قائمة الحصص وحاول مرة أخرى.',
    type: AppErrorType.notFound,
    isRetryable: false,
  );

  static const AppErrorModel _lessonSaveError = AppErrorModel(
    code: 'lesson_save_failed',
    message: 'تعذّر حفظ بيانات الحصة. تحقق من الاتصال ثم حاول مرة أخرى.',
    type: AppErrorType.unknown,
    isRetryable: true,
  );

  static List<CourseModel>? _coursesCache;
  static final Map<String, CourseModel> _draftCourses = <String, CourseModel>{};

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

    return _draftCourses[courseId];
  }

  static String newDraftCourseId() =>
      'course_draft_${DateTime.now().microsecondsSinceEpoch}';

  /// Stores the not-yet-created course used only while lessons are added from
  /// the create-course flow. Draft courses never appear in [load].
  static void upsertDraftCourse({
    required String id,
    required CourseDraft draft,
  }) {
    final CourseModel? existing = _draftCourses[id];

    _draftCourses[id] = CourseModel(
      id: id,
      title: draft.title.trim(),
      description: draft.description.trim(),
      gradeId: draft.gradeId,
      coverAsset: draft.coverAsset,
      access: draft.access,
      lessons: existing?.lessons ?? const <LessonModel>[],
    );
  }

  static List<LessonModel> draftLessonsOf(String id) {
    return List<LessonModel>.unmodifiable(
      _draftCourses[id]?.lessons ?? const <LessonModel>[],
    );
  }

  static void deleteDraftCourse(String id) {
    _draftCourses.remove(id);
  }

  static List<LessonModel> _upsertLesson(
    List<LessonModel> lessons,
    LessonModel lesson,
  ) {
    final List<LessonModel> updated = List<LessonModel>.of(lessons);
    final int index = updated.indexWhere(
      (LessonModel item) => item.id == lesson.id,
    );

    if (index == -1) {
      updated.add(lesson);
    } else {
      updated[index] = lesson;
    }

    return updated;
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

  static Future<Either<AppErrorModel, LessonModel>> saveLesson(
    String courseId,
    LessonModel lesson,
  ) async {
    await Future<void>.delayed(simulatedLatency);

    if (kDummyCoursesScenario == DummyCoursesScenario.failure) {
      return const Left<AppErrorModel, LessonModel>(_lessonSaveError);
    }

    final int courseIndex = _courses.indexWhere(
      (CourseModel course) => course.id == courseId,
    );

    if (courseIndex == -1) {
      final CourseModel? draftCourse = _draftCourses[courseId];

      if (draftCourse == null) {
        return const Left<AppErrorModel, LessonModel>(_notFoundError);
      }

      _draftCourses[courseId] = draftCourse.copyWith(
        lessons: _upsertLesson(draftCourse.lessons, lesson),
      );

      return Right<AppErrorModel, LessonModel>(lesson);
    }

    final CourseModel course = _courses[courseIndex];

    _courses[courseIndex] = course.copyWith(
      lessons: _upsertLesson(course.lessons, lesson),
    );

    return Right<AppErrorModel, LessonModel>(lesson);
  }

  static Future<Either<AppErrorModel, Unit>> deleteLesson(
    String courseId,
    String lessonId,
  ) async {
    await Future<void>.delayed(simulatedLatency);

    if (kDummyCoursesScenario == DummyCoursesScenario.failure) {
      return const Left<AppErrorModel, Unit>(_lessonSaveError);
    }

    final int courseIndex = _courses.indexWhere(
      (CourseModel course) => course.id == courseId,
    );

    if (courseIndex == -1) {
      final CourseModel? draftCourse = _draftCourses[courseId];

      if (draftCourse == null) {
        return const Left<AppErrorModel, Unit>(_notFoundError);
      }

      final bool draftExists = draftCourse.lessons.any(
        (LessonModel lesson) => lesson.id == lessonId,
      );

      if (!draftExists) {
        return const Left<AppErrorModel, Unit>(_lessonNotFoundError);
      }

      _draftCourses[courseId] = draftCourse.copyWith(
        lessons: draftCourse.lessons
            .where((LessonModel lesson) => lesson.id != lessonId)
            .toList(growable: false),
      );

      return const Right<AppErrorModel, Unit>(unit);
    }

    final CourseModel course = _courses[courseIndex];
    final bool exists = course.lessons.any(
      (LessonModel lesson) => lesson.id == lessonId,
    );

    if (!exists) {
      return const Left<AppErrorModel, Unit>(_lessonNotFoundError);
    }

    _courses[courseIndex] = course.copyWith(
      lessons: course.lessons
          .where((LessonModel lesson) => lesson.id != lessonId)
          .toList(growable: false),
    );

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
        lessons: DummyLessonsData.seedFor('course_2'),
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
