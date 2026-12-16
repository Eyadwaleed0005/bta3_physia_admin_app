import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:flutter/material.dart';

class CourseSubscribersSearchNoStudentsState extends StatelessWidget {
  const CourseSubscribersSearchNoStudentsState({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppNoticeCard(
      title: 'لا يوجد طلاب لاختيارهم',
      message: 'لم ينشئ أي طالب حسابًا في هذا الصف بعد.',
    );
  }
}
