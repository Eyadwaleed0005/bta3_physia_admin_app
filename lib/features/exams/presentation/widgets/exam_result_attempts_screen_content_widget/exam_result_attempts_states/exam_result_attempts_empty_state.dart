import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:flutter/material.dart';

class ExamResultAttemptsEmptyState extends StatelessWidget {
  const ExamResultAttemptsEmptyState({
    super.key,
    this.title = 'لم تبدأ محاولات بعد',
    this.message = 'لا توجد محاولات لهذا الامتحان. يمكنك تعديل الأسئلة قبل بدء أول محاولة.',
    this.icon = Icons.groups_outlined,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppNoticeCard(title: title, message: message, icon: icon);
  }
}
