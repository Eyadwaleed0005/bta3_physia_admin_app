import 'dart:io';

import 'package:bta3_physia_admin/core/connection/network/network_info.dart';
import 'package:bta3_physia_admin/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia_admin/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia_admin/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia_admin/core/firebase/firestore/firestore_service.dart';
import 'package:bta3_physia_admin/core/firebase/storage/storage_content_types.dart';
import 'package:bta3_physia_admin/core/firebase/storage/storage_folders.dart';
import 'package:bta3_physia_admin/core/firebase/storage/storage_metadata_fields.dart';
import 'package:bta3_physia_admin/core/firebase/storage/storage_service.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/data/data_sources/lesson_quiz_remote_data_source.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/data/models/lesson_quiz_question_model.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_image_file.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseLessonQuizRemoteDataSource implements LessonQuizRemoteDataSource {
  const FirebaseLessonQuizRemoteDataSource({
    required FirebaseFirestore firebaseFirestore,
    required StorageService storageService,
    required NetworkInfo networkInfo,
  }) : _firebaseFirestore = firebaseFirestore,
       _storageService = storageService,
       _networkInfo = networkInfo;

  final FirebaseFirestore _firebaseFirestore;
  final StorageService _storageService;
  final NetworkInfo _networkInfo;

  CollectionReference<Map<String, dynamic>> get _lessonQuestions =>
      _firebaseFirestore.collection(FirestoreCollections.lessonQuestions);

  @override
  Stream<List<LessonQuizQuestionModel>> streamQuestions({
    required String lessonId,
  }) {
    return FirebaseErrorHandler.executeStream(() {
      return _getQuestionsQuery(lessonId: lessonId)
          .call(_lessonQuestions)
          .snapshots()
          .map(_mapQuestions);
    });
  }

  @override
  Future<void> createQuestion({
    required LessonQuizQuestionModel question,
    LessonQuizQuestionImageFile? image,
  }) {
    return FirebaseErrorHandler.execute(() async {
      _UploadedQuestionImage? uploadedImage;

      try {
        if (image != null) {
          uploadedImage = await _uploadQuestionImage(
            lessonId: question.lessonId,
            image: image,
          );
        }

        final data = Map<String, dynamic>.from(question.toCreateMap());

        data
          ..[FirestoreFields.questionImageUrl] = uploadedImage?.downloadUrl
          ..[FirestoreFields.questionImageStoragePath] =
              uploadedImage?.storagePath
          ..[FirestoreFields.createdAt] = FieldValue.serverTimestamp()
          ..[FirestoreFields.updatedAt] = FieldValue.serverTimestamp();

        await _requireInternetConnection();
        await _lessonQuestions.add(data);
      } catch (error, stackTrace) {
        await _tryDeleteStorageFile(storagePath: uploadedImage?.storagePath);

        Error.throwWithStackTrace(error, stackTrace);
      }
    }, timeout: null);
  }

  @override
  Future<void> updateQuestion({
    required LessonQuizQuestionModel question,
    LessonQuizQuestionImageFile? newImage,
    bool removeCurrentImage = false,
  }) {
    return FirebaseErrorHandler.execute(() async {
      final currentQuestion = await _getRequiredQuestion(
        lessonId: question.lessonId,
        questionId: question.questionId,
      );

      _UploadedQuestionImage? uploadedImage;

      try {
        if (newImage != null) {
          uploadedImage = await _uploadQuestionImage(
            lessonId: question.lessonId,
            image: newImage,
          );
        }

        final data = Map<String, dynamic>.from(question.toUpdateMap());

        data[FirestoreFields.updatedAt] = FieldValue.serverTimestamp();

        if (uploadedImage != null) {
          data
            ..[FirestoreFields.questionImageUrl] = uploadedImage.downloadUrl
            ..[FirestoreFields.questionImageStoragePath] =
                uploadedImage.storagePath;
        } else if (removeCurrentImage) {
          data
            ..[FirestoreFields.questionImageUrl] = null
            ..[FirestoreFields.questionImageStoragePath] = null;
        }

        final documentReference = _lessonQuestions.doc(question.questionId);
        await _requireInternetConnection();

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

        await documentReference.update(data);
      } catch (error, stackTrace) {
        await _tryDeleteStorageFile(storagePath: uploadedImage?.storagePath);

        Error.throwWithStackTrace(error, stackTrace);
      }

      final oldStoragePath = currentQuestion.imageStoragePath;

      final imageWasChanged = uploadedImage != null || removeCurrentImage;

      final shouldDeleteOldImage =
          imageWasChanged &&
          oldStoragePath != null &&
          oldStoragePath.isNotEmpty &&
          oldStoragePath != uploadedImage?.storagePath;

      if (shouldDeleteOldImage) {
        await _tryDeleteStorageFile(storagePath: oldStoragePath);
      }
    }, timeout: null);
  }

  @override
  Future<void> deleteQuestion({
    required String lessonId,
    required String questionId,
  }) {
    return FirebaseErrorHandler.execute(() async {
      final currentQuestion = await _getRequiredQuestion(
        lessonId: lessonId,
        questionId: questionId,
      );

      await _requireInternetConnection();

      final documentReference = _lessonQuestions.doc(questionId);

      await documentReference.delete();

      await _tryDeleteStorageFile(
        storagePath: currentQuestion.imageStoragePath,
      );
    }, timeout: null);
  }

  @override
  Future<void> saveCorrectAnswers({
    required String lessonId,
    required Map<String, int> correctChoiceIndexes,
  }) {
    return FirebaseErrorHandler.execute(() async {
      final questions = await _getQuestions(lessonId: lessonId);

      final questionIds = questions
          .map((question) => question.questionId)
          .toSet();

      for (final entry in correctChoiceIndexes.entries) {
        final questionId = entry.key;
        final correctChoiceIndex = entry.value;

        if (!questionIds.contains(questionId)) {
          FirebaseErrorHandler.throwFirestoreCode('not-found');
        }

        if (correctChoiceIndex < 0 || correctChoiceIndex > 3) {
          FirebaseErrorHandler.throwFirestoreCode('invalid-argument');
        }
      }

      await Future.wait(
        correctChoiceIndexes.entries.map((entry) async {
          final documentReference = _lessonQuestions.doc(entry.key);
          await _requireInternetConnection();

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

          return await documentReference.update({
            FirestoreFields.correctOption: entry.value,
            FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
          });
        }),
      );
    }, timeout: null);
  }

  Future<List<LessonQuizQuestionModel>> _getQuestions({
    required String lessonId,
  }) async {
    final snapshot = await _getQuestionsQuery(lessonId: lessonId)
        .call(_lessonQuestions)
        .get();

    return _mapQuestions(snapshot);
  }

  Future<LessonQuizQuestionModel> _getRequiredQuestion({
    required String lessonId,
    required String questionId,
  }) async {
    final snapshot = await _lessonQuestions.doc(questionId).get();

    final data = snapshot.data();

    if (!snapshot.exists || data == null) {
      FirebaseErrorHandler.throwFirestoreCode('not-found');
    }

    final question = LessonQuizQuestionModel.fromFirestore(document: snapshot);

    if (question.lessonId != lessonId) {
      FirebaseErrorHandler.throwFirestoreCode('not-found');
    }

    return question;
  }

  FirestoreQueryBuilder _getQuestionsQuery({required String lessonId}) {
    return (collection) {
      return collection.where(FirestoreFields.lessonId, isEqualTo: lessonId);
    };
  }

  List<LessonQuizQuestionModel> _mapQuestions(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final questions = snapshot.docs
        .map(
          (document) =>
              LessonQuizQuestionModel.fromFirestore(document: document),
        )
        .toList();

    questions.sort(_compareQuestions);

    return List<LessonQuizQuestionModel>.unmodifiable(questions);
  }

  int _compareQuestions(
    LessonQuizQuestionModel first,
    LessonQuizQuestionModel second,
  ) {
    final firstCreatedAt = first.createdAt;
    final secondCreatedAt = second.createdAt;

    if (firstCreatedAt == null && secondCreatedAt == null) {
      return first.questionId.compareTo(second.questionId);
    }

    if (firstCreatedAt == null) {
      return 1;
    }

    if (secondCreatedAt == null) {
      return -1;
    }

    final dateComparison = firstCreatedAt.compareTo(secondCreatedAt);

    if (dateComparison != 0) {
      return dateComparison;
    }

    return first.questionId.compareTo(second.questionId);
  }

  Future<_UploadedQuestionImage> _uploadQuestionImage({
    required String lessonId,
    required LessonQuizQuestionImageFile image,
  }) async {
    if (image.bytes.isEmpty) {
      FirebaseErrorHandler.throwStorageCode('invalid-argument');
    }

    final storagePath = _buildImageStoragePath(lessonId: lessonId);

    File? temporaryFile;
    String? uploadedStoragePath;

    try {
      temporaryFile = await _createTemporaryImageFile(image: image);

      final uploadedMetadata = await _storageService.uploadFile(
        localFilePath: temporaryFile.path,
        storagePath: storagePath,
        contentType: StorageContentTypes.jpeg,
        customMetadata: {
          StorageMetadataFields.lessonId: lessonId,
          StorageMetadataFields.originalFileName: image.name,
        },
      );

      uploadedStoragePath = uploadedMetadata.fullPath;

      final downloadUrl = await _storageService.getDownloadUrl(
        storagePath: uploadedStoragePath,
      );

      return _UploadedQuestionImage(
        downloadUrl: downloadUrl,
        storagePath: uploadedStoragePath,
      );
    } catch (error, stackTrace) {
      await _tryDeleteStorageFile(storagePath: uploadedStoragePath);

      Error.throwWithStackTrace(error, stackTrace);
    } finally {
      await _deleteTemporaryFile(temporaryFile);
    }
  }

  Future<File> _createTemporaryImageFile({
    required LessonQuizQuestionImageFile image,
  }) async {
    final fileVersion = DateTime.now().microsecondsSinceEpoch;

    final separator = Platform.pathSeparator;

    final temporaryFile = File(
      '${Directory.systemTemp.path}'
      '${separator}lesson_question_'
      '$fileVersion.jpg',
    );

    await temporaryFile.writeAsBytes(image.bytes, flush: true);

    return temporaryFile;
  }

  String _buildImageStoragePath({required String lessonId}) {
    final fileVersion = DateTime.now().microsecondsSinceEpoch;

    return '${StorageFolders.lessonQuestionImages}/'
        '$lessonId/'
        '$fileVersion.jpg';
  }

  Future<void> _tryDeleteStorageFile({required String? storagePath}) async {
    final normalizedStoragePath = storagePath?.trim() ?? '';

    if (normalizedStoragePath.isEmpty) {
      return;
    }

    try {
      await _storageService.deleteFile(storagePath: normalizedStoragePath);
    } catch (_) {}
  }

  Future<void> _deleteTemporaryFile(File? file) async {
    if (file == null) {
      return;
    }

    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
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

class _UploadedQuestionImage {
  const _UploadedQuestionImage({
    required this.downloadUrl,
    required this.storagePath,
  });

  final String downloadUrl;
  final String storagePath;
}
