import 'package:bta3_physia_admin/core/helper/app_system_ui.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/background/app_screen_backdrop.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_details_content_widgets/course_subscribers_screen_content_widgets/course_subscribers_screen_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CourseSubscribersScreen extends StatelessWidget {
  const CourseSubscribersScreen({super.key});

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
              child: const CourseSubscribersScreenContent(),
            ),
          ),
        ),
      ),
    );
  }
}
