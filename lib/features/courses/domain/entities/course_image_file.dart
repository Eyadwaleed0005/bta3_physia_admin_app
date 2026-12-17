import 'dart:typed_data';

class CourseImageFile {
  const CourseImageFile({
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
