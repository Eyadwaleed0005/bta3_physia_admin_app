import 'package:bta3_physia_admin/core/helper/app_system_ui.dart';
import 'package:bta3_physia_admin/core/widgets/background/app_screen_backdrop.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_view_screen_content_widget/exam_view_screen_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ExamViewScreen extends StatelessWidget {
  const ExamViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.light(),
      child: AppScreenBackdrop(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: const ExamViewScreenContent(),
        ),
      ),
    );
  }
}
