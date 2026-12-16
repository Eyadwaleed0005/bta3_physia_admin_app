import 'dart:io';

import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseCover extends StatelessWidget {
  const CourseCover({super.key, required this.coverSource});

  final String coverSource;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20.r),
      child: AspectRatio(aspectRatio: 1.8, child: _buildImage()),
    );
  }

  Widget _buildImage() {
    final String source = coverSource.trim();

    if (source.isEmpty) {
      return _placeholder(Icons.add_photo_alternate_outlined);
    }

    if (source.startsWith('http://') || source.startsWith('https://')) {
      return CachedNetworkImage(
        imageUrl: source,
        fit: BoxFit.cover,
        placeholder: (BuildContext context, String url) {
          return _placeholder(Icons.image_outlined);
        },
        errorWidget: (BuildContext context, String url, Object error) {
          return _placeholder(Icons.broken_image_outlined);
        },
      );
    }

    return Image.file(
      File(source),
      fit: BoxFit.cover,
      errorBuilder:
          (BuildContext context, Object error, StackTrace? stackTrace) {
            return _placeholder(Icons.broken_image_outlined);
          },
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
