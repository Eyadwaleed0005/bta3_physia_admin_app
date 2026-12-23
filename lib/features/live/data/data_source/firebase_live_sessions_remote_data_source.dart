import 'package:bta3_physia_admin/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia_admin/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia_admin/core/firebase/firestore/firestore_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/live_session_model.dart';
import 'live_sessions_remote_data_source.dart';

class FirebaseLiveSessionsRemoteDataSource
    implements LiveSessionsRemoteDataSource {
  const FirebaseLiveSessionsRemoteDataSource({
    required FirebaseFirestore firebaseFirestore,
  }) : _firebaseFirestore = firebaseFirestore;

  final FirebaseFirestore _firebaseFirestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firebaseFirestore.collection(FirestoreCollections.liveSessions);

  @override
  Future<List<LiveSessionModel>> getLiveSessions() {
    return _execute(() async {
      final snapshot = await _collection.get();

      return snapshot.docs
          .map((document) {
            return LiveSessionModel.fromMap(<String, dynamic>{
              ...document.data(),
              FirestoreFields.gradeId: document.id,
            });
          })
          .toList(growable: false);
    });
  }

  @override
  Future<void> saveLiveSession({required LiveSessionModel liveSession}) {
    return _execute(() async {
      final String gradeId = liveSession.gradeId.trim();

      await _collection.doc(gradeId).set(liveSession.toMap());
    });
  }

  @override
  Future<void> deleteLiveSession({required String gradeId}) {
    return _execute(() async {
      await _collection.doc(gradeId.trim()).delete();
    });
  }

  Future<T> _execute<T>(Future<T> Function() operation) {
    return FirebaseErrorHandler.execute<T>(operation);
  }
}
