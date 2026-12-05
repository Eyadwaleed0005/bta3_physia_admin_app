import 'package:bta3_physia_admin/core/errors/exceptions/firebase_remote_exception.dart';
import 'package:bta3_physia_admin/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia_admin/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia_admin/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia_admin/features/grades/data/models/grade_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'grades_remote_data_source.dart';

class FirebaseGradesRemoteDataSource implements GradesRemoteDataSource {
  final FirebaseFirestore _firebaseFirestore;

  const FirebaseGradesRemoteDataSource({
    required FirebaseFirestore firebaseFirestore,
  }) : _firebaseFirestore = firebaseFirestore;

  @override
  Future<List<GradeModel>> getGrades() => _getGrades();

  @override
  Future<List<GradeModel>> getActiveGrades() => _getGrades(isActive: true);

  @override
  Future<List<GradeModel>> getInactiveGrades() => _getGrades(isActive: false);

  Future<List<GradeModel>> _getGrades({bool? isActive}) {
    return _execute(() async {
      Query<Map<String, dynamic>> query = _firebaseFirestore.collection(
        FirestoreCollections.grades,
      );

      if (isActive != null) {
        query = query.where(FirestoreFields.isActive, isEqualTo: isActive);
      }

      final snapshot = await query.get();

      return _mapGrades(snapshot);
    });
  }

  List<GradeModel> _mapGrades(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final List<GradeModel> grades = snapshot.docs.map((document) {
      return GradeModel.fromMap(documentId: document.id, map: document.data());
    }).toList();

    // Sorted here so the active/inactive queries do not need a composite
    // Firestore index for the equality filter plus displayOrder ordering.
    grades.sort(
      (GradeModel a, GradeModel b) => a.displayOrder.compareTo(b.displayOrder),
    );

    return grades;
  }

  @override
  Future<void> addGrade({required String name, required int displayOrder}) {
    return _execute<void>(() async {
      await _firebaseFirestore.collection(FirestoreCollections.grades).add(
        <String, dynamic>{
          FirestoreFields.name: name,
          FirestoreFields.displayOrder: displayOrder,
          FirestoreFields.isActive: true,
          FirestoreFields.createdAt: FieldValue.serverTimestamp(),
          FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
        },
      );
    });
  }

  @override
  Future<void> renameGrade({required String gradeId, required String name}) {
    return _execute<void>(() async {
      await _firebaseFirestore
          .collection(FirestoreCollections.grades)
          .doc(gradeId)
          .update(<String, dynamic>{
            FirestoreFields.name: name,
            FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
          });
    });
  }

  @override
  Future<void> setGradeActive({
    required String gradeId,
    required bool isActive,
  }) {
    return _execute<void>(() async {
      await _firebaseFirestore
          .collection(FirestoreCollections.grades)
          .doc(gradeId)
          .update(<String, dynamic>{
            FirestoreFields.isActive: isActive,
            FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
          });
    });
  }

  Future<T> _execute<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } catch (error, stackTrace) {
      if (error is FirebaseRemoteException) {
        Error.throwWithStackTrace(error, stackTrace);
      }

      final remoteException = FirebaseRemoteException(
        errorModel: FirebaseErrorHandler.handle(error),
      );

      Error.throwWithStackTrace(remoteException, stackTrace);
    }
  }
}
