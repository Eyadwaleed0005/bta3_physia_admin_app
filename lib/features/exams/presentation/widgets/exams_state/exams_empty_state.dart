import 'package:bta3_physia_admin/app/routes/app_images_routes.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:flutter/material.dart';

class ExamsEmptyState extends StatelessWidget {
  const ExamsEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return AppNoticeCard(
      title: 'لم تُنشئ امتحانات بعد',
      message: 'أنشئ امتحانًا عامًا وحدد صفه ومدته وأسئلته.',
      icon: Icons.quiz_outlined,
      svgPath: AppImage().blueChart,
    );
  }
}
