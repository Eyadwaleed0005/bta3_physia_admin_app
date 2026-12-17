import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_state/courses_empty_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_state/courses_failure_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_state/courses_loading_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/courses_screen_content_widgets/course_card.dart';
import 'package:flutter/material.dart';

class CoursesBody extends StatelessWidget {
  const CoursesBody({
    super.key,
    required this.state,
    required this.onOpenCourse,
    required this.onRetry,
  });

  final CourseState state;
  final ValueChanged<CourseEntity> onOpenCourse;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    switch (state.status) {
      case CoursesStatus.loading:
        return const CoursesLoadingState();

      case CoursesStatus.failure:
        return CoursesFailureState(
          message:
              state.errorMessage ?? 'تأكد من الاتصال بالإنترنت وأعد المحاولة.',
          onRetry: onRetry,
        );

      case CoursesStatus.empty:
        return const CoursesEmptyState();

      case CoursesStatus.success:
        if (state.visibleCourses.isEmpty) {
          return AppNoticeCard(
            title: state.selectedFilter == CourseListFilter.paid
                ? 'لا توجد كورسات مدفوعة'
                : 'لا توجد كورسات مجانية',
            message: 'أضف كورسًا ليظهر هنا.',
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: state.visibleCourses.length,
          separatorBuilder: (_, _) => verticalSpace(14),
          itemBuilder: (BuildContext context, int index) {
            final CourseEntity course = state.visibleCourses[index];
            return CourseCard(
              course: course,
              gradeLabel: state.gradeLabelOf(course.gradeId),
              onTap: () => onOpenCourse(course),
            );
          },
        );
    }
  }
}
