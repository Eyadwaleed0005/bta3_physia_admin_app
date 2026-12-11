import 'package:bta3_physia_admin/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia_admin/features/exams/domain/entities/exam_result_entity.dart';
import 'package:bta3_physia_admin/features/exams/domain/entities/exam_results_report_entity.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_results_cubit.dart';
import 'package:bta3_physia_admin/features/students/data/models/dummy_students_data.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:bta3_physia_admin/features/students/presentation/cubit/student_details_cubit.dart';
import 'package:bta3_physia_admin/features/students/presentation/widgets/students_details_widgets/student_profile_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamResultAttemptDetailsSuccessState extends StatelessWidget {
  const ExamResultAttemptDetailsSuccessState({
    super.key,
    required this.cubit,
    required this.report,
    required this.result,
  });

  final ExamResultsCubit cubit;
  final ExamResultsReportEntity report;
  final ExamResultEntity result;

  ////
  // need student logic to loaded
  ////
  @override
  Widget build(BuildContext context) {
    final StudentModel? student = DummyStudentsData.findById(result.studentId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // if (student != null)
        StudentProfileCard(student: student!),
        /*   else
          AppInfoCard(
            title: 'الطالب',
            text: result.studentName.trim().isEmpty
                ? 'طالب'
                : result.studentName.trim(),
            color: ColorPalette.panelGlass,
          ), */
        verticalSpace(16),
        Text(
          report.exam.displayName,
          style: AppTextStyle.font20TextLightBoldTajawal(),
        ),
        verticalSpace(12),
        AppInfoCard(
          title: result.detailsStatusTitle,
          text: result.detailsStatusMessage,
          color: ColorPalette.panelGlass,
        ),
        verticalSpace(18),
        CustomSecondaryButton(
          text: 'إعدادات الطالب',
          onPressed: () => _openStudentSettings(context, student),
          height: 52.h,
          backgroundColor: ColorPalette.panelGlass,
          borderColor: ColorPalette.fieldBorder,
          borderWidth: 1,
          borderRadius: 24.r,
          foregroundColor: ColorPalette.textLight,
          textStyle: AppTextStyle.font15TextLightBoldTajawal(),
        ),
        if (result.isCompleted) ...[
          verticalSpace(10),
          CustomSecondaryButton(
            text: 'سجل نتائج الطالب',
            onPressed: () => _openStudentResults(context, student),
            height: 52.h,
            backgroundColor: ColorPalette.panelGlass,
            borderColor: ColorPalette.fieldBorder,
            borderWidth: 1,
            borderRadius: 24.r,
            foregroundColor: ColorPalette.textLight,
            textStyle: AppTextStyle.font15TextLightBoldTajawal(),
          ),
        ],
        verticalSpace(10),
        CustomSecondaryButton(
          text: 'العودة للمحاولات',
          onPressed: () => Navigator.of(context).pop(),
          height: 52.h,
          backgroundColor: ColorPalette.panelGlass,
          borderColor: ColorPalette.fieldBorder,
          borderWidth: 1,
          borderRadius: 24.r,
          foregroundColor: ColorPalette.textLight,
          textStyle: AppTextStyle.font15TextLightBoldTajawal(),
        ),
      ],
    );
  }

  Future<void> _openStudentSettings(
    BuildContext context,
    StudentModel? student,
  ) async {
    if (student == null) {
      showAppToast(
        context,
        message: 'تعذّر العثور على حساب الطالب',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    final NavigatorState navigator = Navigator.of(context);

    await navigator.pushNamed(
      RouteNames.studentDetailsScreen,
      arguments: student.id,
    );

    if (!context.mounted) return;

    if (DummyStudentsData.findById(result.studentId) == null) {
      if (navigator.canPop()) navigator.pop();
      return;
    }

    await cubit.refreshExamResults();
  }

  Future<void> _openStudentResults(
    BuildContext context,
    StudentModel? student,
  ) async {
    if (student == null) {
      showAppToast(
        context,
        message: 'تعذّر العثور على سجل نتائج الطالب',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    final NavigatorState navigator = Navigator.of(context);
    final StudentDetailsCubit studentCubit = getIt<StudentDetailsCubit>()
      ..load(student.id);

    await navigator.pushNamed(
      RouteNames.studentResultsScreen,
      arguments: studentCubit,
    );

    await studentCubit.close();
  }
}
