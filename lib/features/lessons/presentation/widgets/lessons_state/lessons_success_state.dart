import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/features/lessons/domain/entities/lesson_entity.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lessons_screen_content_widget/lesson_card.dart';
import 'package:flutter/material.dart';

class LessonsSuccessState extends StatelessWidget {
  const LessonsSuccessState({
    super.key,
    required this.lessons,
    required this.onLessonTap,
  });

  final List<LessonEntity> lessons;
  final ValueChanged<LessonEntity> onLessonTap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemBuilder: (context, index) => LessonCard(
        lesson: lessons[index],
        onTap: () => onLessonTap(lessons[index]),
      ),
      separatorBuilder: (context, index) => verticalSpace(10),
      itemCount: lessons.length,
    );
  }
}
