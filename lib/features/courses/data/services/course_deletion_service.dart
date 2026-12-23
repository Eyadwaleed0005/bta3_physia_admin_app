import 'package:bta3_physia_admin/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia_admin/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia_admin/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia_admin/core/firebase/storage/storage_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CourseDeletionService {
  const CourseDeletionService({
    required FirebaseFirestore firebaseFirestore,
    required StorageService storageService,
  }) : _firebaseFirestore = firebaseFirestore,
       _storageService = storageService;

  final FirebaseFirestore _firebaseFirestore;
  final StorageService _storageService;

  static const int _batchLimitOfOperationToDelete = 400;
  static const int _numOfDocsToDelete = 30;

  CollectionReference<Map<String, dynamic>> get _courses =>
      _firebaseFirestore.collection(FirestoreCollections.courses);

  CollectionReference<Map<String, dynamic>> get _lessons =>
      _firebaseFirestore.collection(FirestoreCollections.lessons);

  CollectionReference<Map<String, dynamic>> get _lessonQuestions =>
      _firebaseFirestore.collection(FirestoreCollections.lessonQuestions);

  CollectionReference<Map<String, dynamic>> get _studentCollection =>
      _firebaseFirestore.collection(FirestoreCollections.student);

  Future<void> deleteCourse({required String courseId}) {
    return FirebaseErrorHandler.execute(() async {
      final String normalizedCourseId = courseId.trim();
      final DocumentReference<Map<String, dynamic>> courseReference = _courses
          .doc(normalizedCourseId);

      final _CourseDeletionMark? mark = await _markCourseAsDeleting(
        courseReference: courseReference,
      );

      if (mark == null) {
        FirebaseErrorHandler.throwFirestoreCode('not-found');
      }

      try {
        await _deleteCourseCascade(
          courseId: normalizedCourseId,
          courseData: mark.courseData,
        );

        await courseReference.delete();
      } catch (error, stackTrace) {
        if (mark.didSetFlag) {
          await _unmarkCourseAsDeleting(courseReference: courseReference);
        }

        Error.throwWithStackTrace(error, stackTrace);
      }
    }, timeout: null);
  }

  Future<void> _deleteCourseCascade({
    required String courseId,
    required Map<String, dynamic> courseData,
  }) async {
    final QuerySnapshot<Map<String, dynamic>> linkedLessons = await _lessons
        .where(FirestoreFields.courseId, isEqualTo: courseId)
        .get();

    final List<DocumentReference<Map<String, dynamic>>> documentsToDelete =
        <DocumentReference<Map<String, dynamic>>>[];
    final Set<String> storagePaths = <String>{};

    final String? courseImagePath =
        courseData[FirestoreFields.courseImageStoragePath] as String?;

    if (courseImagePath != null && courseImagePath.trim().isNotEmpty) {
      storagePaths.add(courseImagePath.trim());
    }

    final List<String> lessonIds = <String>[];

    for (final QueryDocumentSnapshot<Map<String, dynamic>> lesson
        in linkedLessons.docs) {
      lessonIds.add(lesson.id);
      documentsToDelete.add(lesson.reference);

      final String? pdfStoragePath =
          lesson.data()[FirestoreFields.pdfStoragePath] as String?;

      if (pdfStoragePath != null && pdfStoragePath.trim().isNotEmpty) {
        storagePaths.add(pdfStoragePath.trim());
      }
    }

    for (final List<String> lessonIdChunk in _chunked(
      lessonIds,
      _numOfDocsToDelete,
    )) {
      final QuerySnapshot<Map<String, dynamic>> questions =
          await _lessonQuestions
              .where(FirestoreFields.lessonId, whereIn: lessonIdChunk)
              .get();

      for (final QueryDocumentSnapshot<Map<String, dynamic>> question
          in questions.docs) {
        final String? imageStoragePath =
            question.data()[FirestoreFields.questionImageStoragePath]
                as String?;

        if (imageStoragePath != null && imageStoragePath.trim().isNotEmpty) {
          storagePaths.add(imageStoragePath.trim());
        }

        documentsToDelete.add(question.reference);
      }
    }

    await _detachCourseFromStudents(courseId: courseId, courseData: courseData);

    await _deleteDocumentsInBatches(documentsToDelete);
    await _deleteStorageFiles(storagePaths);
  }

  Future<void> _detachCourseFromStudents({
    required String courseId,
    required Map<String, dynamic> courseData,
  }) async {
    final Set<String> linkedStudentIds = <String>{};
    final Object? rawStudentIds = courseData[FirestoreFields.studentId];

    if (rawStudentIds is List) {
      for (final Object? studentId in rawStudentIds) {
        if (studentId is String && studentId.trim().isNotEmpty) {
          linkedStudentIds.add(studentId.trim());
        }
      }
    }

    final enrolledStudents = await _studentCollection
        .where(FirestoreFields.activeCourseIds, arrayContains: courseId)
        .get();

    for (final student in enrolledStudents.docs) {
      linkedStudentIds.add(student.id);
    }

    if (linkedStudentIds.isEmpty) {
      return;
    }

    final List<String> studentIds = linkedStudentIds.toList(growable: false);

    for (final List<String> studentIdChunk in _chunked(
      studentIds,
      _numOfDocsToDelete,
    )) {
      final existingStudents = await _studentCollection
          .where(FieldPath.documentId, whereIn: studentIdChunk)
          .get();

      if (existingStudents.docs.isEmpty) {
        continue;
      }

      final WriteBatch batch = _firebaseFirestore.batch();

      for (final student in existingStudents.docs) {
        batch.update(student.reference, <String, dynamic>{
          FirestoreFields.activeCourseIds: FieldValue.arrayRemove(<String>[
            courseId,
          ]),
          FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
    }
  }

  Future<_CourseDeletionMark?> _markCourseAsDeleting({
    required DocumentReference<Map<String, dynamic>> courseReference,
  }) {
    return _firebaseFirestore.runTransaction((transaction) async {
      final DocumentSnapshot<Map<String, dynamic>> courseSnapshot =
          await transaction.get(courseReference);

      final Map<String, dynamic>? courseData = courseSnapshot.data();

      if (!courseSnapshot.exists || courseData == null) {
        return null;
      }

      if (courseData[FirestoreFields.isDeleting] == true) {
        return _CourseDeletionMark(courseData: courseData, didSetFlag: false);
      }

      transaction.update(courseReference, <String, dynamic>{
        FirestoreFields.isDeleting: true,
        FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
      });

      return _CourseDeletionMark(courseData: courseData, didSetFlag: true);
    });
  }

  Future<void> _unmarkCourseAsDeleting({
    required DocumentReference<Map<String, dynamic>> courseReference,
  }) async {
    try {
      await _firebaseFirestore.runTransaction((transaction) async {
        final DocumentSnapshot<Map<String, dynamic>> courseSnapshot =
            await transaction.get(courseReference);
        final Map<String, dynamic>? courseData = courseSnapshot.data();

        if (!courseSnapshot.exists || courseData == null) {
          return;
        }

        if (courseData[FirestoreFields.isDeleting] != true) {
          return;
        }

        transaction.update(courseReference, <String, dynamic>{
          FirestoreFields.isDeleting: false,
          FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
        });
      });
    } catch (_) {}
  }

  Future<void> _deleteDocumentsInBatches(
    List<DocumentReference<Map<String, dynamic>>> documents,
  ) async {
    for (final List<DocumentReference<Map<String, dynamic>>> documentChunk
        in _chunked(documents, _batchLimitOfOperationToDelete)) {
      final WriteBatch batch = _firebaseFirestore.batch();

      for (final DocumentReference<Map<String, dynamic>> document
          in documentChunk) {
        batch.delete(document);
      }

      await batch.commit();
    }
  }

  Future<void> _deleteStorageFiles(Set<String> storagePaths) async {
    await Future.wait(
      storagePaths.map((String storagePath) async {
        try {
          await _storageService.deleteFile(storagePath: storagePath);
        } catch (_) {}
      }),
    );
  }

  Iterable<List<T>> _chunked<T>(List<T> values, int chunkSize) sync* {
    for (int start = 0; start < values.length; start += chunkSize) {
      final int end = start + chunkSize < values.length
          ? start + chunkSize
          : values.length;

      yield values.getRange(start, end).toList(growable: false);
    }
  }
}

class _CourseDeletionMark {
  const _CourseDeletionMark({
    required this.courseData,
    required this.didSetFlag,
  });

  final Map<String, dynamic> courseData;
  final bool didSetFlag;
}
