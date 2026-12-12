import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/features/lessons/domain/entities/lesson_entity.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lesson_status_badge.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonCard extends StatelessWidget {
  const LessonCard({super.key, required this.lesson, required this.onTap});

  final LessonEntity lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(20.r);

    return Material(
      color: ColorPalette.fieldFill,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: ColorPalette.fieldBorder, width: 1.w),
          ),
          child: Row(
            children: [
              SizedBox(width: 98.w, child: _buildThumbnail()),
              horizontalSpace(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      lesson.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.font15TextLightBoldTajawal(),
                    ),
                    verticalSpace(16),
                    Wrap(
                      spacing: 12.w,
                      runSpacing: 6.h,
                      children: [
                        LessonStatusBadge(isPublished: lesson.isPublished),
                        if (lesson.hasPdfFile)
                          const _LessonMetaChip(
                            icon: Icons.description_outlined,
                            label: 'مذكرة PDF',
                          ),
                        if (lesson.hasYoutubeVideo)
                          const _LessonMetaChip(
                            icon: Icons.video_collection_outlined,
                            label: 'فيديو',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              horizontalSpace(6),
              Icon(
                Icons.chevron_right_rounded,
                size: 26.r,
                color: ColorPalette.teal200,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    final String? thumbnailUrl = _youtubeThumbnailUrl(lesson.youtubeUrl);

    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: AspectRatio(
        aspectRatio: 1.45,
        child: thumbnailUrl == null
            ? _buildPlaceholder(Icons.play_circle_outline_rounded)
            : CachedNetworkImage(
                imageUrl: thumbnailUrl,
                fit: BoxFit.cover,
                memCacheWidth: 320,
                placeholder: (context, url) {
                  return _buildPlaceholder(Icons.play_circle_outline_rounded);
                },
                errorWidget: (context, url, error) {
                  return _buildPlaceholder(Icons.broken_image_outlined);
                },
              ),
      ),
    );
  }

  Widget _buildPlaceholder(IconData icon) {
    return Container(
      color: ColorPalette.fieldFill,
      alignment: Alignment.center,
      child: Icon(icon, size: 34.r, color: ColorPalette.teal200),
    );
  }
}

String? _youtubeThumbnailUrl(String? value) {
  final String rawUrl = value?.trim() ?? '';

  if (rawUrl.isEmpty) {
    return null;
  }

  final Uri? uri = Uri.tryParse(rawUrl);

  if (uri == null) {
    return null;
  }

  final String host = uri.host.toLowerCase();
  final List<String> segments = uri.pathSegments;

  String? videoId;

  if (host == 'youtu.be') {
    if (segments.isNotEmpty) {
      videoId = segments.first;
    }
  } else if (host == 'youtube.com' || host.endsWith('.youtube.com')) {
    videoId = uri.queryParameters['v'];

    final bool hasPathVideoId =
        segments.length >= 2 &&
        const <String>{'embed', 'shorts', 'live'}.contains(segments.first);

    if ((videoId == null || videoId.trim().isEmpty) && hasPathVideoId) {
      videoId = segments[1];
    }
  }

  final String normalizedVideoId = videoId?.trim() ?? '';

  if (normalizedVideoId.isEmpty) {
    return null;
  }

  return 'https://img.youtube.com/vi/$normalizedVideoId/hqdefault.jpg';
}

class _LessonMetaChip extends StatelessWidget {
  const _LessonMetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.r, color: ColorPalette.textSecondary),
        horizontalSpace(3),
        Text(label, style: AppTextStyle.font11TextSecondaryRegularTajawal()),
      ],
    );
  }
}
