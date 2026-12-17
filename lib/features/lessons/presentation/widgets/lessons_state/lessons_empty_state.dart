import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:flutter/material.dart';

class LessonsEmptyState extends StatelessWidget {
  const LessonsEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppNoticeCard(
      title: 'لم تضف حصصًا بعد',
      message: 'أضف حصة واربطها بفيديو ومذكرة وتدريب.',
      icon: Icons.menu_book_outlined,
    );
  }
}
