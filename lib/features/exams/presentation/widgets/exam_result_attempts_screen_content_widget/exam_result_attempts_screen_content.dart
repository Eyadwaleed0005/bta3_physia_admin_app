import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_results_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_results_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_result_attempts_screen_content_widget/exam_result_attempts_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamResultAttemptsScreenContent extends StatelessWidget {
  const ExamResultAttemptsScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExamResultsCubit, ExamResultsState>(
      builder: (BuildContext context, ExamResultsState state) {
        final ExamResultsCubit cubit = context.read<ExamResultsCubit>();

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: CustomScreenHeader(
                title: 'محاولات الامتحان',
                subtitle: 'الطلاب والمحاولات الجارية والمكتملة',
                onBack: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 28.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExamResultAttemptsBody(cubit: cubit, state: state),

                    verticalSpace(16),
                    CustomSecondaryButton(
                      text: 'العودة لإدارة الامتحان',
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
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
