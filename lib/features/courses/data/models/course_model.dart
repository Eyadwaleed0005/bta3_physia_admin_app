import 'package:bta3_physia_admin/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia_admin/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CourseModel extends CourseEntity {
  const CourseModel({
    required super.courseId,
    required super.lessonsId,
    required super.studentsId,
    required super.name,
    required super.isPublished,
    required super.description,
    required super.grade,
    super.imageUrl,
    super.imageStoragePath,
    required super.isDeleted,
    required super.isFree,
    this.createdAt,
    this.updatedAt,
  });

  final DateTime? createdAt;
  final DateTime? updatedAt;

  static String countLabel(int count) {
    if (count == 0) return 'لا توجد حصص';
    if (count == 1) return 'حصة واحدة';
    if (count == 2) return 'حصتان';

    return '${toArabicNumbers(count)} حصص';
  }

  factory CourseModel.fromEntity(CourseEntity course) {
    return CourseModel(
      lessonsId: course.lessonsId,
      courseId: course.courseId,
      studentsId: course.studentsId,
      name: course.name,
      isPublished: course.isPublished,
      description: course.description,
      grade: course.grade,
      isDeleted: course.isDeleted,
      isFree: course.isFree,
      imageUrl: course.imageUrl,
      imageStoragePath: course.imageStoragePath,
    );
  }

  factory CourseModel.fromMap({
    required String documentId,
    required Map<String, dynamic> map,
  }) {
    return CourseModel(
      courseId: documentId,
      lessonsId: _readListOfString(map[FirestoreFields.lessonId]),
      studentsId: _readListOfString(map[FirestoreFields.studentId]),
      isPublished: _readBool(map[FirestoreFields.isPublished]),
      createdAt: _readDateTime(map[FirestoreFields.createdAt]),
      updatedAt: _readDateTime(map[FirestoreFields.updatedAt]),
      name: _readString(map[FirestoreFields.name]),
      description: _readString(map[FirestoreFields.description]),
      grade: _readString(map[FirestoreFields.courseGrade]),
      isDeleted: _readBool(map[FirestoreFields.isDeleting]),
      isFree: _readBool(map[FirestoreFields.courseIsFree]),
      imageUrl: _readNullableString(map[FirestoreFields.courseImageUrl]),
      imageStoragePath: _readNullableString(
        map[FirestoreFields.courseImageStoragePath],
      ),
    );
  }

  Map<String, dynamic> toCreateMap() {
    final map = <String, dynamic>{
      FirestoreFields.name: name.trim(),
      FirestoreFields.lessonId: lessonsId,
      FirestoreFields.studentId: studentsId,
      FirestoreFields.description: description.trim(),
      FirestoreFields.isPublished: isPublished,

      FirestoreFields.courseGrade: grade,
      FirestoreFields.isDeleting: isDeleted,
      FirestoreFields.courseIsFree: isFree,
      FirestoreFields.createdAt: FieldValue.serverTimestamp(),
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    };

    return map;
  }

  Map<String, dynamic> toUpdateMap() {
    // lessonId and studentId are derived arrays owned by their own writers
    // (lesson create/update/delete for lessonId, enrollment for studentId),
    // each using arrayUnion / arrayRemove. Writing them here would overwrite
    // them with the course snapshot held by the screen, which can be stale and
    // silently drop lessons or subscribers added after the screen was opened.
    final map = <String, dynamic>{
      FirestoreFields.name: name.trim(),
      FirestoreFields.description: description.trim(),
      FirestoreFields.isPublished: isPublished,
      FirestoreFields.courseGrade: grade,
      FirestoreFields.courseIsFree: isFree,
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    };

    return map;
  }

  static String _readString(dynamic value) {
    return value is String ? value.trim() : '';
  }

  static String? _readNullableString(dynamic value) {
    if (value is! String) {
      return null;
    }

    final String normalizedValue = value.trim();

    return normalizedValue.isEmpty ? null : normalizedValue;
  }

  static List<String> _readListOfString(dynamic value) {
    if (value is! List) {
      return <String>[];
    }

    return value
        .whereType<String>()
        .map((String item) => item.trim())
        .where((String item) => item.isNotEmpty)
        .toList(growable: false);
  }

  static bool _readBool(dynamic value) {
    return value is bool ? value : false;
  }

  static DateTime? _readDateTime(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    if (value is String) {
      return DateTime.tryParse(value);
    }

    return null;
  }
}
