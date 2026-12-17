import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:bta3_physia_admin/features/students/presentation/widgets/students_details_widgets/student_profile_card.dart';
import 'package:bta3_physia_admin/features/students/presentation/widgets/students_dialogs/students_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StudentsDetailsBody extends StatelessWidget {
  const StudentsDetailsBody({super.key, required this.student});

  final StudentEntity student;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        StudentProfileCard(student: student),
        verticalSpace(16),
        CustomButton(
          text: 'الكورسات والتفعيلات',
          onPressed: () {
            Navigator.of(context)
                .pushNamed(RouteNames.studentCoursesScreen, arguments: student);
          },
          height: 50.h,
          background: ColorPalette.accent,
          foreground: ColorPalette.textPrimary,
          borderRadius: 24.r,
          textStyle: AppTextStyle.font15TextPrimaryBoldTajawal(),
        ),
        verticalSpace(16),
        AppActionTile(
          icon: Icons.bar_chart_rounded,
          title: 'سجل النتائج',
          subtitle: 'نتائج امتحانات الصف الحالي',
          onTap: () {
            Navigator.of(context)
                .pushNamed(RouteNames.studentResultsScreen, arguments: student);
          },
        ),
        verticalSpace(10),
        CustomButton(
          text: 'حذف الطالب',
          onPressed: () => showDeleteStudentDialog(context, student),
          height: 50.h,
          background: ColorPalette.fieldFill,
          borderRadius: 24.r,
          borderColor: ColorPalette.border,
          textStyle: AppTextStyle.font18TextPrimaryBoldTajawal(),
        ),
        verticalSpace(10),
        AppActionTile(
          icon: Icons.school_outlined,
          title: 'تغيير الصف الدراسي',
          subtitle: 'تحديث الصف والمحتوى المتاح',
          onTap: () => showStudentGradeDialog(context, student),
        ),
        verticalSpace(10),
        AppActionTile(
          icon: student.isLoggedIn
              ? Icons.pause_circle_outline_rounded
              : Icons.play_circle_outline_rounded,
          title: student.isLoggedIn ? 'إيقاف الحساب' : 'إعادة تفعيل الحساب',
          subtitle: student.isLoggedIn
              ? 'منع الطالب من استخدام الحساب'
              : 'السماح للطالب باستخدام الحساب',
          onTap: () => showAccountStatusDialog(context, student),
        ),
      ],
    );
  }
}
