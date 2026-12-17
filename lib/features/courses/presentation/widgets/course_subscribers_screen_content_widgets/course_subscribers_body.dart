import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_subscribers_screen_content_widgets/course_subscriber_card.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_subscribers_screen_content_widgets/course_subscribers_summary.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseSubscribersBody extends StatelessWidget {
  const CourseSubscribersBody({
    super.key,
    required this.course,
    required this.studentById,
    required this.gradeLabelOf,
    required this.onOpenSearch,
    required this.onUnenroll,
  });

  final CourseEntity course;
  final StudentEntity? Function(String studentId) studentById;
  final String Function(String gradeId) gradeLabelOf;
  final VoidCallback onOpenSearch;
  final ValueChanged<String> onUnenroll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        CourseSubscribersSummary(count: course.subscriberCount),
        verticalSpace(14),
        CustomButton(
          text: 'تفعيل اشتراك طالب',
          onPressed: onOpenSearch,
          height: 52.h,
          background: ColorPalette.accent,
          foreground: ColorPalette.textPrimary,
          borderRadius: 24.r,
          textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
        ),
        verticalSpace(16),
        if (course.studentsId.isEmpty)
          const AppNoticeCard(
            title: 'القائمة فاضية حاليًا',
            message: 'أول ما يتم تفعيل اشتراك طالب في الكورس، هتلاقيه هنا.',
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: course.studentsId.length,
            separatorBuilder: (_, _) => verticalSpace(12),
            itemBuilder: (BuildContext context, int index) {
              final String studentId = course.studentsId[index];
              final StudentEntity? student = studentById(studentId);

              return CourseSubscriberCard(
                studentName: student?.name ?? 'طالب غير معروف',
                studentEmail: student?.email ?? studentId,
                gradeLabel: student == null
                    ? 'الصف الدراسي'
                    : gradeLabelOf(student.gradeId),
                onTap: () => onUnenroll(studentId),
              );
            },
          ),
      ],
    );
  }
}
