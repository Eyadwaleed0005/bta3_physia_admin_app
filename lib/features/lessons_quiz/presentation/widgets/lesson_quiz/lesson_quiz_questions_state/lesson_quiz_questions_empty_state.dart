import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:flutter/material.dart';

class LessonQuizQuestionsEmptyState extends StatelessWidget {
  const LessonQuizQuestionsEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppNoticeCard(
      title: 'لم تضف أسئلة بعد',
      message: 'أضف سؤالًا بأربعة اختيارات، ثم حدد إجابته الصحيحة من القائمة.',
      icon: Icons.quiz_outlined,
    );
  }
}