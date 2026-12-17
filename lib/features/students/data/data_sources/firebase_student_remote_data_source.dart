import 'package:bta3_physia_admin/core/connection/network/network_info.dart';
import 'package:bta3_physia_admin/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia_admin/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia_admin/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia_admin/features/students/data/data_sources/student_remote_data_source.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_result_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseStudentRemoteDataSource implements StudentRemoteDataSource {
  const FirebaseStudentRemoteDataSource({
    required FirebaseFirestore firebaseFirestore,
    required NetworkInfo networkInfo,
  }) : _firebaseFirestore = firebaseFirestore,
       _networkInfo = networkInfo;

  final FirebaseFirestore _firebaseFirestore;
  final NetworkInfo _networkInfo;

  CollectionReference<Map<String, dynamic>> get _studentCollection =>
      _firebaseFirestore.collection(FirestoreCollections.student);

  CollectionReference<Map<String, dynamic>> get _courses =>
      _firebaseFirestore.collection(FirestoreCollections.courses);

  CollectionReference<Map<String, dynamic>> get _exams =>
      _firebaseFirestore.collection(FirestoreCollections.exams);

  CollectionReference<Map<String, dynamic>> get _examResults =>
      _firebaseFirestore.collection(FirestoreCollections.examResults);

  @override
  Future<List<StudentModel>> getStudents() {
    return FirebaseErrorHandler.execute(() async {
      final query = await _studentCollection.get();

      return _mapStudents(query);
    });
  }

  @override
  Future<StudentModel> getStudentById({required String studentId}) {
    return FirebaseErrorHandler.execute(() {
      return _getRequiredStudent(studentId: studentId);
    });
  }

  @override
  Future<void> updateStudent({required StudentModel student}) {
    return FirebaseErrorHandler.execute(() async {
      final String normalizedStudentId = student.studentId.trim();

      if (normalizedStudentId.isEmpty) {
        FirebaseErrorHandler.throwFirestoreCode('invalid-argument');
      }

      await _requireInternetConnection();

      await _studentCollection
          .doc(normalizedStudentId)
          .update(StudentModel.fromEntity(student).toUpdateMap());
    });
  }

  @override
  Future<void> deleteStudent({required String studentId}) {
    return FirebaseErrorHandler.execute(() async {
      final String normalizedStudentId = studentId.trim();

      if (normalizedStudentId.isEmpty) {
        FirebaseErrorHandler.throwFirestoreCode('invalid-argument');
      }

      await _requireInternetConnection();

      final QuerySnapshot<Map<String, dynamic>> courseSnapshot = await _courses
          .where(FirestoreFields.studentId, arrayContains: normalizedStudentId)
          .get();

      final WriteBatch batch = _firebaseFirestore.batch();

      for (final DocumentSnapshot<Map<String, dynamic>> course
          in courseSnapshot.docs) {
        batch.update(course.reference, <String, dynamic>{
          FirestoreFields.studentId: FieldValue.arrayRemove(<String>[
            normalizedStudentId,
          ]),
        });
      }

      batch.delete(_studentCollection.doc(normalizedStudentId));

      await batch.commit();
    });
  }

  @override
  Future<List<StudentResultModel>> getStudentResults({
    required String studentId,
    required String gradeId,
  }) {
    return FirebaseErrorHandler.execute(() async {
      final String normalizedStudentId = studentId.trim();
      final String normalizedGradeId = gradeId.trim();

      if (normalizedStudentId.isEmpty) {
        FirebaseErrorHandler.throwFirestoreCode('invalid-argument');
      }

      await _requireInternetConnection();

      final QuerySnapshot<Map<String, dynamic>> snapshot = await _examResults
          .where(FirestoreFields.studentId, isEqualTo: normalizedStudentId)
          .get();

      final List<StudentResultModel> results = snapshot.docs
          .map((document) {
            return StudentResultModel.fromMap(
              resultId: document.id,
              map: document.data(),
            );
          })
          .where((StudentResultModel result) {
            if (!result.isSubmitted) return false;
            if (result.totalScore <= 0) return false;
            if (result.score < 0 || result.score > result.totalScore) {
              return false;
            }
            if (normalizedGradeId.isNotEmpty &&
                result.gradeId != normalizedGradeId) {
              return false;
            }

            return true;
          })
          .toList(growable: false);

      results.sort((StudentResultModel first, StudentResultModel second) {
        final DateTime firstDate = first.submittedAt ?? first.startedAt;
        final DateTime secondDate = second.submittedAt ?? second.startedAt;

        return secondDate.compareTo(firstDate);
      });

      final Set<String> examIds = results
          .map((StudentResultModel result) => result.examId)
          .where((String examId) => examId.isNotEmpty)
          .toSet();

      final Map<String, String> examNames = await _resolveExamNames(examIds);

      return List<StudentResultModel>.unmodifiable(
        results.map((StudentResultModel result) {
          return result.copyWith(
            examName: examNames[result.examId] ?? 'امتحان غير متاح',
          );
        }),
      );
    });
  }

  Future<Map<String, String>> _resolveExamNames(Set<String> examIds) async {
    if (examIds.isEmpty) {
      return const <String, String>{};
    }

    final List<String> ids = examIds.toList(growable: false);
    final Map<String, String> names = <String, String>{};

    final List<DocumentSnapshot<Map<String, dynamic>>> examDocuments =
        await Future.wait(ids.map((String examId) => _exams.doc(examId).get()));

    for (final DocumentSnapshot<Map<String, dynamic>> document
        in examDocuments) {
      final Map<String, dynamic> data =
          document.data() ?? const <String, dynamic>{};
      final dynamic value = data[FirestoreFields.examName];
      final String name = value is String ? value.trim() : '';

      if (name.isNotEmpty) {
        names[document.id] = name;
      }
    }

    return names;
  }

  Future<StudentModel> _getRequiredStudent({required String studentId}) async {
    final String normalizedStudentId = studentId.trim();

    final snapshot = await _studentCollection.doc(normalizedStudentId).get();

    final data = snapshot.data();

    if (!snapshot.exists || data == null) {
      FirebaseErrorHandler.throwFirestoreCode('not-found');
    }

    return StudentModel.fromMap(documentId: snapshot.id, map: data);
  }

  List<StudentModel> _mapStudents(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final students = snapshot.docs.map((document) {
      return StudentModel.fromMap(
        documentId: document.id,
        map: document.data(),
      );
    }).toList();

    students.sort((first, second) {
      final firstCreatedAt = first.createdAt;
      final secondCreatedAt = second.createdAt;

      if (firstCreatedAt == null && secondCreatedAt == null) {
        return first.name.compareTo(second.name);
      }

      if (firstCreatedAt == null) {
        return 1;
      }

      if (secondCreatedAt == null) {
        return -1;
      }

      final dateComparison = secondCreatedAt.compareTo(firstCreatedAt);

      if (dateComparison != 0) {
        return dateComparison;
      }

      return first.name.compareTo(second.name);
    });

    return List<StudentModel>.unmodifiable(students);
  }

  Future<void> _requireInternetConnection() async {
    bool isConnected = false;

    try {
      isConnected = await _networkInfo.isConnected;
    } catch (_) {
      isConnected = false;
    }

    if (isConnected) {
      return;
    }

    throw FirebaseException(
      plugin: 'cloud_firestore',
      code: 'no-internet',
      message: 'No internet connection is currently available.',
    );
  }
}
