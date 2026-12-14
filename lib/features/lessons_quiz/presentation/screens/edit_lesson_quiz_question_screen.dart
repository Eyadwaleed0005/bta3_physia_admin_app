import 'package:bta3_physia_admin/core/helper/app_system_ui.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/background/app_screen_backdrop.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/args/lesson_quiz_args.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/edit_lesson_quiz_question_screen_content_widget/edit_lesson_quiz_question_screen_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EditLessonQuizQuestionScreen extends StatelessWidget {
  const EditLessonQuizQuestionScreen({super.key, required this.args});

  final LessonQuizQuestionEditArgs args;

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
              child: EditLessonQuizQuestionScreenContent(args: args),
            ),
          ),
        ),
      ),
    );
  }
}