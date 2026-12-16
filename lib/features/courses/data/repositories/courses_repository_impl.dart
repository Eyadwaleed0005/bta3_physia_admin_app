import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia_admin/core/errors/exceptions/firebase_remote_exception.dart';
import 'package:bta3_physia_admin/features/courses/data/data_sources/courses_remote_data_source.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_image_file.dart';
import 'package:bta3_physia_admin/features/courses/domain/repositories/courses_repository.dart';
import 'package:dartz/dartz.dart';

class CoursesRepositoryImpl implements CoursesRepository {
  const CoursesRepositoryImpl({
    required CoursesRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final CoursesRemoteDataSource _remoteDataSource;

  @override
  Future<Either<AppErrorModel, List<CourseEntity>>> getCourses() {
    return _execute<List<CourseEntity>>(() async {
      final lessons = await _remoteDataSource.getCourses();

      return List<CourseEntity>.unmodifiable(lessons);
    });
  }

  @override
  Future<Either<AppErrorModel, CourseEntity>> getCourseById({
    required String courseId,
  }) {
    return _execute<CourseEntity>(() {
      return _remoteDataSource.getCourseById(courseId: courseId);
    });
  }

  @override
  Future<Either<AppErrorModel, Unit>> createCourse({
    required CourseEntity course,
    CourseImageFile? image,
  }) {
    return _execute<Unit>(() async {
      final courseModel = CourseModel.fromEntity(course);

      await _remoteDataSource.createCourse(course: courseModel, image: image);

      return unit;
    });
  }

  @override
  Future<Either<AppErrorModel, Unit>> updateCourse({
    required CourseEntity course,
    CourseImageFile? image,
    bool removeCurrentImage = false,
  }) {
    return _execute<Unit>(() async {
      final courseModel = CourseModel.fromEntity(course);

      await _remoteDataSource.updateCourse(
        course: courseModel,
        image: image,
        removeCurrentImage: removeCurrentImage,
      );

      return unit;
    });
  }

  @override
  Future<Either<AppErrorModel, Unit>> updateEnrollment({
    required String courseId,
    required String studentId,
    required bool isEnrolled,
  }) {
    return _execute<Unit>(() async {
      await _remoteDataSource.updateCourseEnrollment(
        courseId: courseId,
        studentId: studentId,
        isEnrolled: isEnrolled,
      );

      return unit;
    });
  }

  @override
  Future<Either<AppErrorModel, Unit>> deleteCourse({required String courseId}) {
    return _execute<Unit>(() async {
      await _remoteDataSource.deleteCourse(courseId: courseId);

      return unit;
    });
  }

  Future<Either<AppErrorModel, T>> _execute<T>(
    Future<T> Function() operation,
  ) async {
    try {
      final result = await operation();

      return Right<AppErrorModel, T>(result);
    } on FirebaseRemoteException catch (error) {
      return Left<AppErrorModel, T>(error.errorModel);
    }
  }
}
