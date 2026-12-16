import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_subscribers_screen_content_widgets/search_result_tile.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:flutter/material.dart';

class CourseSubscribersSearchResultsState extends StatelessWidget {
  const CourseSubscribersSearchResultsState({
    super.key,
    required this.results,
    required this.labelOf,
    required this.isSubscribed,
    required this.canSubscribe,
    required this.onStudentTap,
  });

  final List<StudentModel> results;
  final String Function(StudentModel student) labelOf;
  final bool Function(StudentModel student) isSubscribed;
  final bool Function(StudentModel student) canSubscribe;
  final ValueChanged<StudentModel> onStudentTap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemCount: results.length,
      separatorBuilder: (BuildContext context, int index) => verticalSpace(10),
      itemBuilder: (BuildContext context, int index) {
        final StudentModel student = results[index];

        return SearchResultTile(
          student: student,
          studentLabel: labelOf(student),
          isSubscribed: isSubscribed(student),
          canSubscribe: canSubscribe(student),
          onTap: () => onStudentTap(student),
        );
      },
    );
  }
}
