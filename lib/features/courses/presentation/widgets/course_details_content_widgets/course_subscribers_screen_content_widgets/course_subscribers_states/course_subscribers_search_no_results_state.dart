import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:flutter/material.dart';

class CourseSubscribersSearchNoResultsState extends StatelessWidget {
  const CourseSubscribersSearchNoResultsState({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppNoticeCard(
      title: 'لا توجد نتائج',
      message: 'لا يوجد طالب في صف الكورس بهذا الاسم أو البريد الإلكتروني.',
    );
  }
}
