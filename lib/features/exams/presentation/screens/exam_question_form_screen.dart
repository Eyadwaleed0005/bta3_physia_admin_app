import 'package:bta3_physia_admin/core/helper/app_system_ui.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/background/app_screen_backdrop.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_questions_screen_content_widget/exam_question_form_screen_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ExamQuestionFormScreen extends StatelessWidget {
  const ExamQuestionFormScreen({super.key, this.questionId});

  final String? questionId;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.light(),
      child: Scaffold(
        backgroundColor: ColorPalette.screenBackground,
        body: SafeArea(
          child: AppScreenBackdrop(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: ExamQuestionFormScreenContent(questionId: questionId),
            ),
          ),
        ),
      ),
    );
  }
}
