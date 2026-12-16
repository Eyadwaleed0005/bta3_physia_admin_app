import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_image_file.dart';

abstract class CoursesRemoteDataSource {
  Future<List<CourseModel>> getCourses();

  Future<CourseModel> getCourseById({required String courseId});

  Future<void> createCourse({
    required CourseModel course,
    CourseImageFile? image,
  });

  Future<void> updateCourse({
    required CourseModel course,
    CourseImageFile? image,
    bool removeCurrentImage = false,
  });

  Future<void> updateCourseEnrollment({
    required String courseId,
    required String studentId,
    required bool isEnrolled,
  });

  Future<void> deleteCourse({required String courseId});
}
