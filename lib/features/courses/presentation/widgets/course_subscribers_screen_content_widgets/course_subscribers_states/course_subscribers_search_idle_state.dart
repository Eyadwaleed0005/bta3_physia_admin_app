import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:flutter/material.dart';

class CourseSubscribersSearchIdleState extends StatelessWidget {
  const CourseSubscribersSearchIdleState({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppInfoCard(
      color: ColorPalette.panelGlass,
      text: 'ابحث بحساب الطالب لتغيير حالة الطالب لهذا الكورس',
    );
  }
}
