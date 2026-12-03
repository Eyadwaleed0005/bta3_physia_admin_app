import 'arabic_numbers_helper.dart';

const Set<String> supportedImageExtensions = <String>{
  'jpg',
  'jpeg',
  'png',
  'webp',
  'heic',
  'heif',
};

String fileExtensionOf(String fileName) {
  final int dotIndex = fileName.lastIndexOf('.');

  if (dotIndex == -1) return '';

  return fileName.substring(dotIndex + 1).toLowerCase();
}

bool isSupportedImageFile(String fileName) {
  return supportedImageExtensions.contains(fileExtensionOf(fileName));
}

String formatFileSize(int bytes) {
  if (bytes < 1024) {
    return '${toArabicNumbers(bytes)} بايت';
  }

  final double kiloBytes = bytes / 1024;

  if (kiloBytes < 1024) {
    return '${toArabicNumbers(kiloBytes.round())} كيلوبايت';
  }

  return '${toArabicNumbers((kiloBytes / 1024).round())} ميجابايت';
}
