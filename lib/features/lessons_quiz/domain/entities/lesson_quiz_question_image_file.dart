import 'dart:typed_data';

class LessonQuizQuestionImageFile {
  const LessonQuizQuestionImageFile({
    required this.name,
    required this.sizeInBytes,
    required this.bytes,
    this.path,
  });

  final String name;
  final int sizeInBytes;
  final Uint8List bytes;
  final String? path;
}
