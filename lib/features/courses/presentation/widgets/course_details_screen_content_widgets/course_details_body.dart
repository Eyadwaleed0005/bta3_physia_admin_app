import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_subscribers_screen_content_widgets/course_subscribers_summary.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/courses_screen_content_widgets/course_cover.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/courses_screen_content_widgets/course_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseDetailsBody extends StatelessWidget {
  const CourseDetailsBody({
    super.key,
    required this.state,
    required this.course,
    required this.gradeLabel,
    required this.onOpenLessons,
    required this.onOpenSettings,
    required this.onOpenSubscribers,
    required this.onDelete,
  });

  final CourseDetailsState state;
  final CourseEntity course;
  final String gradeLabel;
  final VoidCallback onOpenLessons;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenSubscribers;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        CourseCover(coverSource: course.imageUrl ?? ''),
        verticalSpace(14),
        Text(course.name, style: AppTextStyle.font22TextLightBoldTajawal()),
        verticalSpace(4),
        Text(gradeLabel, style: AppTextStyle.font13TextMutedRegularTajawal()),
        verticalSpace(4),
        CourseStatusBadge(isPublished: course.isPublished),
        verticalSpace(18),
        AppActionTile(
          title: 'حصص الكورس',
          subtitle: course.hasLessons
              ? '${CourseModel.countLabel(course.lessonCount)} · '
                    'الفيديوهات والمذكرات والتدريبات'
              : 'لا توجد حصص بعد · إضافة الفيديوهات والمذكرات والتدريبات',
          icon: Icons.menu_book_outlined,
          onTap: state.isDeleting ? () {} : onOpenLessons,
        ),
        verticalSpace(10),
        AppActionTile(
          title: 'إعدادات الكورس',
          subtitle: 'تعديل الاسم والغلاف والبيانات',
          icon: Icons.person_outline_rounded,
          onTap: state.isDeleting ? () {} : onOpenSettings,
        ),
        verticalSpace(10),
        CustomButton(
          text: 'حذف الكورس',
          onPressed: onDelete,
          isLoading: state.isDeleting,
          height: 52.h,
          background: ColorPalette.panelGlass,
          borderColor: ColorPalette.fieldBorder,
          borderWidth: 1,
          borderRadius: 24.r,
          foreground: ColorPalette.textLight,
          textStyle: AppTextStyle.font15TextLightBoldTajawal(),
        ),
        if (course.isPaid) ...[
          verticalSpace(16),
          CourseSubscribersSummary(count: course.subscriberCount),
          if (course.subscriberCount == 0) ...[
            verticalSpace(12),
            const AppNoticeCard(
              title: 'لا يوجد مشتركون',
              message: 'لم يتم تفعيل أي طالب في هذا الكورس بعد.',
            ),
          ],
          verticalSpace(12),
          CustomButton(
            text: 'عرض قائمة المشتركين',
            onPressed: state.isDeleting ? null : onOpenSubscribers,
            height: 50.h,
            background: ColorPalette.accent,
            foreground: ColorPalette.textPrimary,
            borderRadius: 24.r,
            textStyle: AppTextStyle.font15TextPrimaryBoldTajawal(),
          ),
        ],
        if (course.isFree) ...[
          verticalSpace(16),
          AppNoticeCard(
            title: 'الكورس متاح مجانًا',
            message:
                'كل طلاب $gradeLabel يقدرون مشاهدة محتوى الكورس دون تفعيل اشتراك.',
          ),
        ],
      ],
    );
  }
}
