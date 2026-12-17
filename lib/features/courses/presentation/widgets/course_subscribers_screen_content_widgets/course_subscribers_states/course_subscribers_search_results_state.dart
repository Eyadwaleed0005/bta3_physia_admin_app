import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_subscribers_screen_content_widgets/search_result_tile.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:flutter/material.dart';

class CourseSubscribersSearchResultsState extends StatelessWidget {
  const CourseSubscribersSearchResultsState({
    super.key,
    required this.results,
    required this.labelOf,
    required this.gradeLabelOf,
    required this.isSubscribed,
    required this.canSubscribe,
    required this.onStudentTap,
  });

  final List<StudentEntity> results;
  final String Function(StudentEntity student) labelOf;
  final String Function(String gradeId) gradeLabelOf;
  final bool Function(StudentEntity student) isSubscribed;
  final bool Function(StudentEntity student) canSubscribe;
  final ValueChanged<StudentEntity> onStudentTap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemCount: results.length,
      separatorBuilder: (BuildContext context, int index) => verticalSpace(10),
      itemBuilder: (BuildContext context, int index) {
        final StudentEntity student = results[index];

        return SearchResultTile(
          student: student,
          studentLabel: labelOf(student),
          gradeLabel: gradeLabelOf(student.gradeId),
          isSubscribed: isSubscribed(student),
          canSubscribe: canSubscribe(student),
          onTap: () => onStudentTap(student),
        );
      },
    );
  }
}
