import 'package:bta3_physia_admin/core/connection/network/network_info.dart';
import 'package:bta3_physia_admin/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia_admin/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia_admin/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia_admin/core/firebase/storage/storage_content_types.dart';
import 'package:bta3_physia_admin/core/firebase/storage/storage_folders.dart';
import 'package:bta3_physia_admin/core/firebase/storage/storage_metadata_fields.dart';
import 'package:bta3_physia_admin/core/firebase/storage/storage_service.dart';
import 'package:bta3_physia_admin/features/courses/data/data_sources/courses_remote_data_source.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/data/services/course_deletion_service.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_image_file.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseCoursesRemoteDataSource implements CoursesRemoteDataSource {
  const FirebaseCoursesRemoteDataSource({
    required FirebaseFirestore firebaseFirestore,
    required StorageService storageService,
    required NetworkInfo networkInfo,
    required CourseDeletionService courseDeletionService,
  }) : _firebaseFirestore = firebaseFirestore,
       _storageService = storageService,
       _networkInfo = networkInfo,
       _courseDeletionService = courseDeletionService;

  final FirebaseFirestore _firebaseFirestore;
  final StorageService _storageService;
  final NetworkInfo _networkInfo;
  final CourseDeletionService _courseDeletionService;

  CollectionReference<Map<String, dynamic>> get _courseCollection =>
      _firebaseFirestore.collection(FirestoreCollections.courses);

  CollectionReference<Map<String, dynamic>> get _studentCollection =>
      _firebaseFirestore.collection(FirestoreCollections.student);

  @override
  Future<List<CourseModel>> getCourses() {
    return _execute(() async {
      final query = await _courseCollection.get();

      return _mapCourses(query);
    });
  }

  @override
  Future<CourseModel> getCourseById({required String courseId}) {
    return FirebaseErrorHandler.execute(() {
      return _getRequiredCourse(courseId: courseId);
    });
  }

  @override
  Future<void> createCourse({
    required CourseModel course,
    CourseImageFile? image,
  }) {
    return _execute(() async {
      final String courseId = course.courseId.trim();

      if (courseId.isEmpty) {
        FirebaseErrorHandler.throwFirestoreCode('invalid-argument');
      }

      _UploadedCourseImage? uploadedImage;

      try {
        if (image != null) {
          uploadedImage = await _uploadImage(courseId: courseId, image: image);
        }

        final data = Map<String, dynamic>.from(course.toCreateMap());

        data
          ..[FirestoreFields.courseImageUrl] = uploadedImage?.downloadUrl
          ..[FirestoreFields.courseImageStoragePath] =
              uploadedImage?.storagePath
          ..[FirestoreFields.createdAt] = FieldValue.serverTimestamp()
          ..[FirestoreFields.updatedAt] = FieldValue.serverTimestamp();

        await _requireInternetConnection();
        await _courseCollection.doc(courseId).set(data);
      } catch (error, stackTrace) {
        await _tryDeleteStorageFile(storagePath: uploadedImage?.storagePath);

        Error.throwWithStackTrace(error, stackTrace);
      }
    });
  }

  @override
  Future<void> updateCourse({
    required CourseModel course,
    CourseImageFile? image,
    bool removeCurrentImage = false,
  }) {
    return FirebaseErrorHandler.execute(() async {
      final String courseId = course.courseId.trim();
      final CourseModel currentCourse = await _getRequiredCourse(
        courseId: courseId,
      );

      if (currentCourse.isDeleted) {
        FirebaseErrorHandler.throwFirestoreCode(
          'failed-precondition',
          message: 'الدورة قيد الحذف',
        );
      }
      _UploadedCourseImage? uploadedImage;

      try {
        if (image != null) {
          uploadedImage = await _uploadImage(courseId: courseId, image: image);
        }

        final data = Map<String, dynamic>.from(course.toUpdateMap());

        data[FirestoreFields.updatedAt] = FieldValue.serverTimestamp();

        if (uploadedImage != null) {
          data
            ..[FirestoreFields.courseImageUrl] = uploadedImage.downloadUrl
            ..[FirestoreFields.courseImageStoragePath] =
                uploadedImage.storagePath;
        } else if (removeCurrentImage) {
          data
            ..[FirestoreFields.courseImageUrl] = null
            ..[FirestoreFields.courseImageStoragePath] = null;
        }

        await _requireInternetConnection();
        await _courseCollection.doc(courseId).update(data);
      } catch (error, stackTrace) {
        await _tryDeleteStorageFile(storagePath: uploadedImage?.storagePath);

        Error.throwWithStackTrace(error, stackTrace);
      }

      final String oldStoragePath =
          currentCourse.imageStoragePath?.trim() ?? '';
      final bool imageWasChanged = uploadedImage != null || removeCurrentImage;
      final bool shouldDeleteOldImage =
          imageWasChanged &&
          oldStoragePath.isNotEmpty &&
          oldStoragePath != uploadedImage?.storagePath;

      if (shouldDeleteOldImage) {
        await _tryDeleteStorageFile(storagePath: oldStoragePath);
      }
    }, timeout: null);
  }

  @override
  Future<void> updateCourseEnrollment({
    required String courseId,
    required String studentId,
    required bool isEnrolled,
  }) {
    return FirebaseErrorHandler.execute(() async {
      final String normalizedCourseId = courseId.trim();
      final String normalizedStudentId = studentId.trim();

      if (normalizedCourseId.isEmpty || normalizedStudentId.isEmpty) {
        FirebaseErrorHandler.throwFirestoreCode('invalid-argument');
      }

      await _requireInternetConnection();

      final FieldValue courseIdsField = isEnrolled
          ? FieldValue.arrayUnion(<String>[normalizedCourseId])
          : FieldValue.arrayRemove(<String>[normalizedCourseId]);
      final FieldValue studentIdsField = isEnrolled
          ? FieldValue.arrayUnion(<String>[normalizedStudentId])
          : FieldValue.arrayRemove(<String>[normalizedStudentId]);

      final WriteBatch batch = _firebaseFirestore.batch();

      batch.update(_courseCollection.doc(normalizedCourseId), <String, dynamic>{
        FirestoreFields.studentId: studentIdsField,
        FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
      });
      batch.update(
        _studentCollection.doc(normalizedStudentId),
        <String, dynamic>{
          FirestoreFields.activeCourseIds: courseIdsField,
          FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
        },
      );

      await batch.commit();
    });
  }

  @override
  Future<void> deleteCourse({required String courseId}) {
    return FirebaseErrorHandler.execute(() async {
      final String normalizedCourseId = courseId.trim();

      await _requireInternetConnection();
      await _courseDeletionService.deleteCourse(courseId: normalizedCourseId);
    }, timeout: null);
  }

  Future<CourseModel> _getRequiredCourse({required String courseId}) async {
    final String normalizedCourseId = courseId.trim();

    final snapshot = await _courseCollection.doc(normalizedCourseId).get();

    final data = snapshot.data();

    if (!snapshot.exists || data == null) {
      FirebaseErrorHandler.throwFirestoreCode('not-found');
    }

    return CourseModel.fromMap(documentId: snapshot.id, map: data);
  }

  List<CourseModel> _mapCourses(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final courses = snapshot.docs
        .map((document) {
          return CourseModel.fromMap(
            documentId: document.id,
            map: document.data(),
          );
        })
        .where((CourseModel course) => !course.isDeleted)
        .toList();

    courses.sort((first, second) {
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

    return List<CourseModel>.unmodifiable(courses);
  }

  Future<_UploadedCourseImage> _uploadImage({
    required String courseId,
    required CourseImageFile image,
  }) async {
    if (image.bytes.isEmpty) {
      FirebaseErrorHandler.throwStorageCode('invalid-argument');
    }

    final String extension = _imageExtension(image.name);
    final String storagePath = _buildImageStoragePath(
      courseId: courseId,
      extension: extension,
    );

    try {
      final uploadedMetadata = await _storageService.uploadData(
        data: image.bytes,
        storagePath: storagePath,
        contentType: _imageContentType(extension),
        customMetadata: {
          StorageMetadataFields.courseId: courseId,
          StorageMetadataFields.originalFileName: image.name,
        },
      );

      final downloadUrl = await _storageService.getDownloadUrl(
        storagePath: uploadedMetadata.fullPath,
      );

      return _UploadedCourseImage(
        downloadUrl: downloadUrl,
        storagePath: uploadedMetadata.fullPath,
      );
    } catch (error, stackTrace) {
      await _tryDeleteStorageFile(storagePath: storagePath);

      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  String _buildImageStoragePath({
    required String courseId,
    required String extension,
  }) {
    final fileVersion = DateTime.now().microsecondsSinceEpoch;

    return '${StorageFolders.courseImages}/'
        '$courseId/'
        '$fileVersion.$extension';
  }

  String _imageExtension(String fileName) {
    final normalizedName = fileName.trim().toLowerCase();
    final int dotIndex = normalizedName.lastIndexOf('.');

    if (dotIndex == -1 || dotIndex == normalizedName.length - 1) {
      return 'jpg';
    }

    final String extension = normalizedName.substring(dotIndex + 1);

    return switch (extension) {
      'jpeg' => 'jpg',
      'jpg' || 'png' || 'webp' => extension,
      _ => 'jpg',
    };
  }

  String _imageContentType(String extension) {
    return switch (extension) {
      'png' => StorageContentTypes.png,
      'webp' => StorageContentTypes.webp,
      _ => StorageContentTypes.jpeg,
    };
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

class _UploadedCourseImage {
  const _UploadedCourseImage({
    required this.downloadUrl,
    required this.storagePath,
  });

  final String downloadUrl;
  final String storagePath;
}
