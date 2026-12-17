import 'dart:io';

import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseCover extends StatelessWidget {
  const CourseCover({
    super.key,
    required this.coverAsset,
    this.aspectRatio = 1.8,
    this.borderRadius = 22,
  });

  final String coverAsset;
  final double aspectRatio;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(borderRadius.r);

    return ClipRRect(
      borderRadius: radius,
      child: AspectRatio(aspectRatio: aspectRatio, child: _buildImage()),
    );
  }

  Widget _buildImage() {
    final String source = coverAsset.trim();

    if (source.isEmpty) {
      return _placeholder(Icons.add_photo_alternate_outlined);
    }

    Widget onError(BuildContext context, Object error, StackTrace? stackTrace) {
      return _placeholder(Icons.broken_image_outlined);
    }

    if (source.startsWith('assets/')) {
      return Image.asset(
        source,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: onError,
      );
    }

    return Image.file(
      File(source),
      fit: BoxFit.cover,
      width: double.infinity,
      errorBuilder: onError,
    );
  }

  Widget _placeholder(IconData icon) {
    return Container(
      color: ColorPalette.fieldFill,
      alignment: Alignment.center,
      child: Icon(icon, size: 42.r, color: ColorPalette.teal200),
    );
  }
}
