import 'package:bta3_physia_admin/core/helper/app_system_ui.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/background/app_screen_backdrop.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/args/lesson_args.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/edit_lesson_screen_content_widget/edit_lesson_screen_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EditLessonScreen extends StatelessWidget {
  const EditLessonScreen({super.key, required this.args});

  final LessonDataScreenArgs args;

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
              child: EditLessonScreenContent(args: args),
            ),
          ),
        ),
      ),
    );
  }
}
