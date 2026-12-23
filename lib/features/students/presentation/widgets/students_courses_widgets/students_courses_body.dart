import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:bta3_physia_admin/features/students/presentation/cubit/student_courses_state.dart';
import 'package:bta3_physia_admin/features/students/presentation/widgets/students_courses_widgets/student_course_card.dart';
import 'package:bta3_physia_admin/features/students/presentation/widgets/students_dialogs/students_dialogs.dart';
import 'package:flutter/material.dart';

class StudentsCoursesBody extends StatelessWidget {
  const StudentsCoursesBody({super.key, required this.state});

  final StudentCoursesState state;

  @override
  Widget build(BuildContext context) {
    final StudentEntity student = state.student!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          student.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyle.font16TextLightBoldTajawal(),
        ),
        verticalSpace(2),
        Text(
          state.gradeName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyle.font12TextMutedRegularTajawal(),
        ),
        verticalSpace(18),
        if (state.courses.isEmpty)
          const AppNoticeCard(
            title: 'لا توجد كورسات مدفوعة',
            message: 'لا توجد كورسات مدفوعة متاحة لهذا الصف الدراسي.',
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: state.courses.length,
            itemBuilder: (BuildContext context, int index) {
              final CourseEntity course = state.courses[index];

              return StudentCourseCard(
                course: course,
                isActive: state.isCourseActive(course.courseId),
                isBusy:
                    state.isUpdatingCourse &&
                    state.updatingCourseId == course.courseId,
                openDialog: () =>
                    showActivationCourseDialog(context, student, course),
              );
            },
            separatorBuilder: (BuildContext context, int index) =>
                verticalSpace(14),
          ),
        verticalSpace(4),
        Text(
          'تفعيل الكورس يتم للكورسات المدفوعه فقط و يمنح الطالب الوصول للمحتوى والامتحانات الخاصة به.',
          textAlign: TextAlign.start,
          style: AppTextStyle.font13TextMutedRegularTajawal(),
        ),
      ],
    );
  }
}
