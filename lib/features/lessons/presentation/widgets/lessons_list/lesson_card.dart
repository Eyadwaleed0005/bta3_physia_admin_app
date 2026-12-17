import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/courses_screen_content_widgets/course_cover.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lesson_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonCard extends StatelessWidget {
  const LessonCard({super.key, required this.lesson, required this.onTap});

  final LessonModel lesson;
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
              SizedBox(
                width: 98.w,
                child: CourseCover(
                  coverAsset: lesson.coverAsset,
                  aspectRatio: 1.45,
                  borderRadius: 14,
                ),
              ),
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
                        if (lesson.hasMemo)
                          const _LessonMetaChip(
                            icon: Icons.description_outlined,
                            label: 'مذكرة PDF',
                          ),
                        if (lesson.hasExam)
                          _LessonMetaChip(
                            icon: Icons.quiz_outlined,
                            label: lesson.examLabel,
                          ),
                        if (lesson.hasUrl)
                          _LessonMetaChip(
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
