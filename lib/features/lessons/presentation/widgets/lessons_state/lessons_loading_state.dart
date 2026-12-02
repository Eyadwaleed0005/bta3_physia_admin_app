import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:flutter/material.dart';

class LessonsLoadingState extends StatelessWidget {
  const LessonsLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 56),
      child: Center(
        child: AppLoadingIndicator(
          color: ColorPalette.teal200,
          size: 18,
          title: 'جارٍ تحميل الحصص',
        ),
      ),
    );
  }
}
