import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/features/home/data/models/courses_overview_model.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_screen_content_widgets/course_subscription_card.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_states/home_empty_state.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_screen_content_widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseSubscriptionSection extends StatelessWidget {
  const CourseSubscriptionSection({super.key, this.courses, this.onViewCourse});

  final CoursesOverviewModel? courses;
  final ValueChanged<CourseSubscription>? onViewCourse;

  @override
  Widget build(BuildContext context) {
    final CourseSubscription? most = courses?.mostSubscribed;
    final CourseSubscription? least = courses?.leastSubscribed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionHeader(lastUpdatedAt: courses?.lastUpdatedAt),
        verticalSpace(14),
        if (most != null && least != null) ...[
          CourseSubscriptionCard(
            title: 'الأكثر اشتراكًا',
            titleColor: ColorPalette.accent,
            subscription: most,
            onViewCourse: () => onViewCourse?.call(most),
          ),
          verticalSpace(14),
          CourseSubscriptionCard(
            title: 'الأقل اشتراكًا',
            titleColor: ColorPalette.textSecondary,
            subscription: least,
            onViewCourse: () => onViewCourse?.call(least),
          ),
          verticalSpace(14),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: ColorPalette.teal400.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Text(
              'تشمل المقارنة الكورسات غير المنشورة وتستبعد الكورسات المجانية.',
              textAlign: TextAlign.center,
              style: AppTextStyle.font11TextMutedRegularTajawal(),
            ),
          ),
        ] else
          const HomeEmptyState(
            title: 'لا توجد كورسات للمقارنة',
            message: 'لا توجد كورسات مدفوعة حالياً. ستظهر المقارنة بعد إضافة أول كورس مدفوع.',
          ),
      ],
    );
  }
}
