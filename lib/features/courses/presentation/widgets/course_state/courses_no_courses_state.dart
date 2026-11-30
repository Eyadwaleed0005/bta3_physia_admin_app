import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:flutter/material.dart';

class CoursesNoCoursesState extends StatelessWidget {
  const CoursesNoCoursesState({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppNoticeCard(
      title: 'لا توجد كورسات بعد',
      message: 'ستظهر الكورسات هنا بعد إضافتها.',
    );
  }
}
