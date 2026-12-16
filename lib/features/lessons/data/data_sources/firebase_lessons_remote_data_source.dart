import 'package:bta3_physia_admin/core/connection/network/network_info.dart';
import 'package:bta3_physia_admin/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia_admin/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia_admin/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia_admin/core/firebase/storage/storage_content_types.dart';
import 'package:bta3_physia_admin/core/firebase/storage/storage_folders.dart';
import 'package:bta3_physia_admin/core/firebase/storage/storage_metadata_fields.dart';
import 'package:bta3_physia_admin/core/firebase/storage/storage_service.dart';
import 'package:bta3_physia_admin/features/lessons/data/data_sources/lessons_remote_data_source.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseLessonsRemoteDataSource implements LessonsRemoteDataSource {
  const FirebaseLessonsRemoteDataSource({
    required FirebaseFirestore firebaseFirestore,
    required StorageService storageService,
    required NetworkInfo networkInfo,
  }) : _firebaseFirestore = firebaseFirestore,
       _storageService = storageService,
       _networkInfo = networkInfo;

  final FirebaseFirestore _firebaseFirestore;
  final StorageService _storageService;
  final NetworkInfo _networkInfo;

  static const int _batchLimit = 400;

  CollectionReference<Map<String, dynamic>> get _lessonCollection =>
      _firebaseFirestore.collection(FirestoreCollections.lessons);

  @override
  Future<List<LessonModel>> getLessons() {
    return _execute(() async {
      final query = await _lessonCollection.get();

      return _mapLessons(query);
    });
  }

  @override
  Future<LessonModel> getLessonById({required String lessonId}) {
    return FirebaseErrorHandler.execute(() {
      return _getRequiredLesson(lessonId: lessonId);
    });
  }

  @override
  Stream<List<LessonModel>> streamLessons({required String courseId}) {
    return FirebaseErrorHandler.executeStream(() async* {
      final Set<String> lessonIds = await _getCourseLessonIds(
        courseId: courseId,
      );

      yield* _lessonCollection.snapshots().map((snapshot) {
        final lessons = _mapLessons(snapshot).where((LessonModel lesson) {
          return lessonIds.contains(lesson.lessonId);
        });

        return List<LessonModel>.unmodifiable(lessons);
      });
    });
  }

  Future<Set<String>> _getCourseLessonIds({required String courseId}) async {
    final String normalizedCourseId = courseId.trim();

    final snapshot = await _firebaseFirestore
        .collection(FirestoreCollections.courses)
        .doc(normalizedCourseId)
        .get();
    final Map<String, dynamic>? data = snapshot.data();

    if (!snapshot.exists || data == null) {
      FirebaseErrorHandler.throwFirestoreCode('not-found');
    }

    final Object? value = data[FirestoreFields.lessonId];

    if (value is! List) {
      return <String>{};
    }

    return value
        .whereType<String>()
        .map((String id) => id.trim())
        .where((String id) => id.isNotEmpty)
        .toSet();
  }

  @override
  Future<void> createLesson({
    required LessonModel lesson,
    String? localPdfFilePath,
  }) {
    return _execute(() async {
      final String requestedLessonId = lesson.lessonId.trim();
      final String? localPath = localPdfFilePath?.trim();
      final String courseId = lesson.courseId?.trim() ?? '';

      final bool hasPdfFile = localPath != null && localPath.isNotEmpty;

      await _requireInternetConnection();

      if (requestedLessonId.isEmpty) {
        FirebaseErrorHandler.throwFirestoreCode('invalid-argument');
      }
      final DocumentReference<Map<String, dynamic>> lessonReference =
          _lessonCollection.doc(requestedLessonId);

      final String lessonId = lessonReference.id;

      String? uploadedPdfStoragePath;

      try {
        LessonModel lessonToCreate = lesson;

        if (hasPdfFile) {
          final String pdfFileName = lesson.pdfFileName?.trim() ?? 'lesson.pdf';
          final String newStoragePath = _buildPdfStoragePath(
            lessonId: lessonId,
          );

          final uploadedMetadata = await _storageService.uploadFile(
            localFilePath: localPath,
            storagePath: newStoragePath,
            contentType: StorageContentTypes.pdf,
            customMetadata: {
              StorageMetadataFields.lessonId: lessonId,
              StorageMetadataFields.originalFileName: pdfFileName,
            },
          );

          uploadedPdfStoragePath = uploadedMetadata.fullPath;

          lessonToCreate = _copyLessonWithPdf(
            lesson: lesson,
            lessonId: lessonId,
            pdfStoragePath: uploadedMetadata.fullPath,
            pdfFileName: pdfFileName,
            pdfFileSize: uploadedMetadata.size ?? lesson.pdfFileSize ?? 0,
          );
        }

        final WriteBatch batch = _firebaseFirestore.batch();

        batch.set(lessonReference, lessonToCreate.toCreateMap());

        if (courseId.isNotEmpty) {
          batch.update(
            _firebaseFirestore
                .collection(FirestoreCollections.courses)
                .doc(courseId),
            <String, dynamic>{
              FirestoreFields.lessonId: FieldValue.arrayUnion(<String>[
                lessonId,
              ]),
            },
          );
        }

        await batch.commit();
      } catch (error, stackTrace) {
        await _rollbackStorageFile(storagePath: uploadedPdfStoragePath ?? '');

        Error.throwWithStackTrace(error, stackTrace);
      }
    });
  }

  @override
  Future<void> updateLesson({
    required LessonModel lesson,
    String? replacementPdfFilePath,
    bool removeExistingPdf = false,
  }) {
    return FirebaseErrorHandler.execute(() async {
      final String lessonId = lesson.lessonId.trim();

      final LessonModel currentLesson = await _getRequiredLesson(
        lessonId: lessonId,
      );

      final String? replacementPath = replacementPdfFilePath?.trim();
      final bool hasReplacementPdf =
          replacementPath != null && replacementPath.isNotEmpty;

      if (removeExistingPdf && hasReplacementPdf) {
        FirebaseErrorHandler.throwFirestoreCode('invalid-argument');
      }

      final String oldStoragePath = currentLesson.pdfStoragePath?.trim() ?? '';

      if (removeExistingPdf) {
        await _requireInternetConnection();
        await _commitLessonUpdate(
          lessonId: lessonId,
          data: lesson.toUpdateMap(removePdf: true),
        );

        if (oldStoragePath.isNotEmpty) {
          await _tryDeleteStorageFile(storagePath: oldStoragePath);
        }

        return;
      }

      if (!hasReplacementPdf) {
        final LessonModel updatedLesson = _copyLessonWithPdf(
          lesson: lesson,
          lessonId: lessonId,
          pdfStoragePath: currentLesson.pdfStoragePath ?? '',
          pdfFileName: currentLesson.pdfFileName ?? '',
          pdfFileSize: currentLesson.pdfFileSize ?? 0,
        );

        await _requireInternetConnection();
        await _commitLessonUpdate(
          lessonId: lessonId,
          data: updatedLesson.toUpdateMap(),
        );

        return;
      }

      final String newPdfFileName = lesson.pdfFileName?.trim() ?? 'lesson.pdf';
      final String newStoragePath = _buildPdfStoragePath(lessonId: lessonId);

      var didUploadNewPdf = false;

      try {
        final uploadedMetadata = await _storageService.uploadFile(
          localFilePath: replacementPath,
          storagePath: newStoragePath,
          contentType: StorageContentTypes.pdf,
          customMetadata: {
            StorageMetadataFields.lessonId: lessonId,
            StorageMetadataFields.originalFileName: newPdfFileName,
          },
        );

        didUploadNewPdf = true;

        final LessonModel updatedLesson = _copyLessonWithPdf(
          lesson: lesson,
          lessonId: lessonId,
          pdfStoragePath: uploadedMetadata.fullPath,
          pdfFileName: newPdfFileName,
          pdfFileSize: uploadedMetadata.size ?? lesson.pdfFileSize ?? 0,
        );

        await _requireInternetConnection();
        await _commitLessonUpdate(
          lessonId: lessonId,
          data: updatedLesson.toUpdateMap(),
        );
      } catch (error, stackTrace) {
        if (didUploadNewPdf) {
          await _rollbackStorageFile(storagePath: newStoragePath);
        }

        Error.throwWithStackTrace(error, stackTrace);
      }

      if (oldStoragePath.isNotEmpty && oldStoragePath != newStoragePath) {
        await _tryDeleteStorageFile(storagePath: oldStoragePath);
      }
    }, timeout: null);
  }

  Future<void> _commitLessonUpdate({
    required String lessonId,
    required Map<String, dynamic> data,
  }) async {
    await _lessonCollection.doc(lessonId).update(data);
  }

  @override
  Future<void> deleteLesson({required String lessonId}) {
    return FirebaseErrorHandler.execute(() async {
      final String normalizedLessonId = lessonId.trim();

      final LessonModel currentLesson = await _getRequiredLesson(
        lessonId: normalizedLessonId,
      );

      final String courseId = currentLesson.courseId?.trim() ?? '';
      final String pdfStoragePath = currentLesson.pdfStoragePath?.trim() ?? '';

      await _requireInternetConnection();

      final QuerySnapshot<Map<String, dynamic>> questions =
          await _firebaseFirestore
              .collection(FirestoreCollections.lessonQuestions)
              .where(FirestoreFields.lessonId, isEqualTo: normalizedLessonId)
              .get();

      final Set<String> questionImagePaths = <String>{};

      for (int start = 0; start < questions.docs.length; start += _batchLimit) {
        final WriteBatch batch = _firebaseFirestore.batch();

        for (final question in questions.docs.skip(start).take(_batchLimit)) {
          final String? imageStoragePath =
              question.data()[FirestoreFields.questionImageStoragePath]
                  as String?;

          if (imageStoragePath != null && imageStoragePath.trim().isNotEmpty) {
            questionImagePaths.add(imageStoragePath.trim());
          }
          batch.delete(question.reference);
        }

        await batch.commit();
      }

      final WriteBatch lessonBatch = _firebaseFirestore.batch();

      lessonBatch.delete(_lessonCollection.doc(normalizedLessonId));

      if (courseId.isNotEmpty) {
        lessonBatch.update(
          _firebaseFirestore
              .collection(FirestoreCollections.courses)
              .doc(courseId),
          <String, dynamic>{
            FirestoreFields.lessonId: FieldValue.arrayRemove(<String>[
              normalizedLessonId,
            ]),
          },
        );
      }

      await lessonBatch.commit();

      if (pdfStoragePath.isNotEmpty) {
        await _tryDeleteStorageFile(storagePath: pdfStoragePath);
      }

      for (final String imagePath in questionImagePaths) {
        await _tryDeleteStorageFile(storagePath: imagePath);
      }
    }, timeout: null);
  }

  Future<LessonModel> _getRequiredLesson({required String lessonId}) async {
    final normalizedLessonId = lessonId.trim();

    final snapshot = await _lessonCollection.doc(normalizedLessonId).get();

    final data = snapshot.data();

    if (!snapshot.exists || data == null) {
      FirebaseErrorHandler.throwFirestoreCode('not-found');
    }

    return LessonModel.fromMap(documentId: snapshot.id, map: data);
  }

  LessonModel _copyLessonWithPdf({
    required LessonModel lesson,
    required String lessonId,
    required String pdfStoragePath,
    required String pdfFileName,
    required int pdfFileSize,
  }) {
    return LessonModel(
      lessonId: lessonId,
      courseId: lesson.courseId,
      title: lesson.title,
      subtitle: lesson.subtitle,
      youtubeUrl: lesson.youtubeUrl,
      pdfStoragePath: pdfStoragePath,
      pdfFileName: pdfFileName,
      pdfFileSize: pdfFileSize,
      isPublished: lesson.isPublished,
      createdAt: lesson.createdAt,
      updatedAt: lesson.updatedAt,
    );
  }

  String _buildPdfStoragePath({required String lessonId}) {
    final fileVersion = DateTime.now().microsecondsSinceEpoch;

    return '${StorageFolders.lessons}/'
        '$lessonId/'
        '$fileVersion.pdf';
  }

  Future<void> _tryDeleteStorageFile({required String? storagePath}) async {
    final String normalizedStoragePath = storagePath?.trim() ?? '';

    if (normalizedStoragePath.isEmpty) {
      return;
    }

    try {
      await _storageService.deleteFile(storagePath: normalizedStoragePath);
    } catch (_) {}
  }

  Future<void> _rollbackStorageFile({required String storagePath}) async {
    final normalizedStoragePath = storagePath.trim();

    if (normalizedStoragePath.isEmpty) {
      return;
    }

    try {
      await _storageService.deleteFile(storagePath: normalizedStoragePath);
    } catch (_) {}
  }

  List<LessonModel> _mapLessons(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final lessons = snapshot.docs.map((document) {
      return LessonModel.fromMap(documentId: document.id, map: document.data());
    }).toList();

    lessons.sort((first, second) {
      final firstCreatedAt = first.createdAt;
      final secondCreatedAt = second.createdAt;

      if (firstCreatedAt == null && secondCreatedAt == null) {
        return first.title.compareTo(second.title);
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

      return first.title.compareTo(second.title);
    });

    return List<LessonModel>.unmodifiable(lessons);
  }

  Future<T> _execute<T>(Future<T> Function() operation) {
    return FirebaseErrorHandler.execute<T>(operation);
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
