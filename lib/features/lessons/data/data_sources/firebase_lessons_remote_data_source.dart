import 'package:bta3_physia_admin/core/connection/network/network_info.dart';
import 'package:bta3_physia_admin/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia_admin/core/firebase/firestore/firestore_collections.dart';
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
  Stream<List<LessonModel>> streamLessons() {
    return FirebaseErrorHandler.executeStream(() {
      return _lessonCollection.snapshots().map(_mapLessons);
    });
  }

  @override
  Future<void> createLesson({
    required LessonModel lesson,
    String? localPdfFilePath,
  }) {
    return _execute(() async {
      final lessonId = lesson.lessonId.trim();
      final localPath = localPdfFilePath?.trim();
      final normalizedDocumentId = lessonId.trim();

      final hasPdfFile = localPath != null && localPath.isNotEmpty;
      await _requireInternetConnection();

      if (!hasPdfFile) {
        if (normalizedDocumentId.isNotEmpty) {
          return await _lessonCollection
              .doc(lessonId)
              .set(lesson.toCreateMap());
        }
        await _lessonCollection.add(lesson.toCreateMap());
        return;
      }

      final pdfFileName = lesson.pdfFileName?.trim() ?? 'lesson.pdf';

      final newStoragePath = _buildPdfStoragePath(lessonId: lessonId);

      var didUploadPdf = false;

      try {
        final uploadedMetadata = await _storageService.uploadFile(
          localFilePath: localPath,
          storagePath: newStoragePath,
          contentType: StorageContentTypes.pdf,
          customMetadata: {
            StorageMetadataFields.lessonId: lessonId,
            StorageMetadataFields.originalFileName: pdfFileName,
          },
        );

        didUploadPdf = true;

        final persistedLesson = _copyLessonWithPdf(
          lesson: lesson,
          pdfStoragePath: uploadedMetadata.fullPath,
          pdfFileName: pdfFileName,
          pdfFileSize: uploadedMetadata.size ?? lesson.pdfFileSize ?? 0,
        );

        if (normalizedDocumentId.isNotEmpty) {
          return await _lessonCollection
              .doc(lessonId)
              .set(persistedLesson.toCreateMap());
        }
        await _lessonCollection.add(persistedLesson.toCreateMap());
        return;
      } catch (error, stackTrace) {
        if (didUploadPdf) {
          await _rollbackStorageFile(storagePath: newStoragePath);
        }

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
      final lessonId = lesson.lessonId.trim();

      final currentLesson = await _getRequiredLesson(lessonId: lessonId);

      final replacementPath = replacementPdfFilePath?.trim();

      final hasReplacementPdf =
          replacementPath != null && replacementPath.isNotEmpty;

      if (removeExistingPdf && hasReplacementPdf) {
        FirebaseErrorHandler.throwFirestoreCode('invalid-argument');
      }

      if (removeExistingPdf) {
        final oldStoragePath = currentLesson.pdfStoragePath?.trim() ?? '';
        await _requireInternetConnection();

        final documentReference = _lessonCollection.doc(lessonId);
        final snapshot = await documentReference.get(
          const GetOptions(source: Source.server),
        );
        if (!snapshot.exists) {
          throw FirebaseException(
            plugin: 'cloud_firestore',
            code: 'not-found',
            message: 'The requested document was not found.',
          );
        }
        await documentReference.update(lesson.toUpdateMap(removePdf: true));

        if (oldStoragePath.isNotEmpty) {
          await _deleteStorageFile(storagePath: oldStoragePath);
        }

        return;
      }

      if (!hasReplacementPdf) {
        final updatedLesson = _copyLessonWithPdf(
          lesson: lesson,
          pdfStoragePath: currentLesson.pdfStoragePath ?? '',
          pdfFileName: currentLesson.pdfFileName ?? '',
          pdfFileSize: currentLesson.pdfFileSize ?? 0,
        );
        await _requireInternetConnection();

        final documentReference = _lessonCollection.doc(lessonId);
        final snapshot = await documentReference.get(
          const GetOptions(source: Source.server),
        );
        if (!snapshot.exists) {
          throw FirebaseException(
            plugin: 'cloud_firestore',
            code: 'not-found',
            message: 'The requested document was not found.',
          );
        }
        await documentReference.update(updatedLesson.toUpdateMap());

        return;
      }

      final newPdfFileName = lesson.pdfFileName?.trim() ?? 'lesson.pdf';

      final newStoragePath = _buildPdfStoragePath(lessonId: lessonId);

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

        final updatedLesson = _copyLessonWithPdf(
          lesson: lesson,
          pdfStoragePath: uploadedMetadata.fullPath,
          pdfFileName: newPdfFileName,
          pdfFileSize: uploadedMetadata.size ?? lesson.pdfFileSize ?? 0,
        );

        await _requireInternetConnection();

        final documentReference = _lessonCollection.doc(lessonId);
        final snapshot = await documentReference.get(
          const GetOptions(source: Source.server),
        );
        if (!snapshot.exists) {
          throw FirebaseException(
            plugin: 'cloud_firestore',
            code: 'not-found',
            message: 'The requested document was not found.',
          );
        }
        await documentReference.update(updatedLesson.toUpdateMap());
      } catch (error, stackTrace) {
        if (didUploadNewPdf) {
          await _rollbackStorageFile(storagePath: newStoragePath);
        }

        Error.throwWithStackTrace(error, stackTrace);
      }

      final oldStoragePath = currentLesson.pdfStoragePath?.trim() ?? '';

      if (oldStoragePath.isNotEmpty && oldStoragePath != newStoragePath) {
        await _deleteStorageFile(storagePath: oldStoragePath);
      }
    }, timeout: null);
  }

  @override
  Future<void> deleteLesson({required String lessonId}) {
    return FirebaseErrorHandler.execute(() async {
      final normalizedLessonId = lessonId.trim();

      final currentLesson = await _getRequiredLesson(
        lessonId: normalizedLessonId,
      );

      final storagePath = currentLesson.pdfStoragePath?.trim() ?? '';

      if (storagePath.isNotEmpty) {
        await _deleteStorageFile(storagePath: storagePath);
      }

      await _requireInternetConnection();

      final documentReference = _lessonCollection.doc(lessonId);

      await documentReference.delete();
    });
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
    required String pdfStoragePath,
    required String pdfFileName,
    required int pdfFileSize,
  }) {
    return LessonModel(
      lessonId: lesson.lessonId,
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

  Future<void> _deleteStorageFile({required String storagePath}) {
    return _storageService.deleteFile(storagePath: storagePath.trim());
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
