import 'package:bta3_physia_admin/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StudentModel extends StudentEntity {
  StudentModel({
    required super.studentId,
    required super.activeCourseIds,
    required super.name,
    required super.email,
    required super.phone,
    required super.gradeId,
    required super.isLoggedIn,
    this.createdAt,
    this.updatedAt,
  });

  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory StudentModel.fromEntity(StudentEntity student) {
    return StudentModel(
      studentId: student.studentId,
      name: student.name,
      gradeId: student.gradeId,
      activeCourseIds: student.activeCourseIds,
      email: student.email,
      phone: student.phone,
      isLoggedIn: student.isLoggedIn,
    );
  }

  factory StudentModel.fromMap({
    required String documentId,
    required Map<String, dynamic> map,
  }) {
    return StudentModel(
      studentId: documentId,
      activeCourseIds: _readListOfString(map[FirestoreFields.activeCourseIds]),
      name: _readString(map[FirestoreFields.name]),
      gradeId: _readString(map[FirestoreFields.gradeId]),
      email: _readString(map[FirestoreFields.email]),
      phone: _readString(map[FirestoreFields.phoneNumber]),
      isLoggedIn: _readBool(map[FirestoreFields.isLoggedIn]),
      createdAt: _readDateTime(map[FirestoreFields.createdAt]),
      updatedAt: _readDateTime(map[FirestoreFields.updatedAt]),
    );
  }

  Map<String, dynamic> toCreateMap() {
    final map = <String, dynamic>{
      FirestoreFields.name: name.trim(),
      FirestoreFields.activeCourseIds: activeCourseIds,
      FirestoreFields.gradeId: gradeId,
      FirestoreFields.email: email,
      FirestoreFields.phoneNumber: phone,
      FirestoreFields.isLoggedIn: isLoggedIn,
      FirestoreFields.createdAt: FieldValue.serverTimestamp(),
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    };

    return map;
  }

  Map<String, dynamic> toUpdateMap() {
    final map = <String, dynamic>{
      FirestoreFields.name: name.trim(),
      FirestoreFields.gradeId: gradeId,
      FirestoreFields.email: email,
      FirestoreFields.phoneNumber: phone,
      FirestoreFields.isLoggedIn: isLoggedIn,
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    };

    return map;
  }

  static String _readString(dynamic value) {
    return value is String ? value.trim() : '';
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
