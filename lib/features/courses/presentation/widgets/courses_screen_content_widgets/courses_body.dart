import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/courses_state.dart';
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

  final CoursesState state;
  final ValueChanged<CourseModel> onOpenCourse;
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
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: state.visibleCourses.length,
          separatorBuilder: (_, _) => verticalSpace(14),
          itemBuilder: (BuildContext context, int index) {
            final CourseModel course = state.visibleCourses[index];
            return CourseCard(
              course: course,
              onTap: () => onOpenCourse(course),
            );
          },
        );
    }
  }
}
