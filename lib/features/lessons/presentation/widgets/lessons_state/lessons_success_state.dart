import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lessons_list/lesson_card.dart';
import 'package:flutter/material.dart';

class LessonsSuccessState extends StatelessWidget {
  const LessonsSuccessState({
    super.key,
    required this.lessons,
    required this.onLessonTap,
  });

  final List<LessonModel> lessons;
  final ValueChanged<LessonModel> onLessonTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemBuilder: (context, index) => LessonCard(
            lesson: lessons[index],
            onTap: () => onLessonTap(lessons[index]),
          ),
          separatorBuilder: (context, index) => verticalSpace(10),
          itemCount: lessons.length,
        ),
      ],
    );
  }
}
