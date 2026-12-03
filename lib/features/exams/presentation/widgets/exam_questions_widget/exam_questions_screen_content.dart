import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia_admin/features/exams/presentation/args/exam_args.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_questions_widget/exam_question_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamQuestionsScreenContent extends StatelessWidget {
  const ExamQuestionsScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExamQuestionsCubit, ExamQuestionsState>(
      builder: (BuildContext context, ExamQuestionsState state) {
        final ExamQuestionsCubit cubit = context.read<ExamQuestionsCubit>();

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: CustomScreenHeader(
                title: 'أسئلة الامتحان',
                subtitle: 'الدرجة النهائية مجموع درجات الأسئلة',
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
                    CustomButton(
                      text: '+ إضافة سؤال',
                      onPressed: () => _openQuestion(context, cubit),
                      height: 52.h,
                      background: ColorPalette.accent,
                      foreground: ColorPalette.textPrimary,
                      borderRadius: 24.r,
                      textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
                    ),
                    if (state.hasQuestions) ...[
                      verticalSpace(16),
                      ListView.separated(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: state.draft.questions.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            verticalSpace(10),
                        itemBuilder: (BuildContext context, int index) {
                          final question = state.draft.questions[index];

                          return ExamQuestionCard(
                            index: index,
                            question: question,
                            onTap: () => _openQuestion(
                              context,
                              cubit,
                              questionId: question.id,
                            ),
                          );
                        },
                      ),
                    ],
                    verticalSpace(16),
                    CustomSecondaryButton(
                      text: 'العودة إلى الامتحان',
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

  void _openQuestion(
    BuildContext context,
    ExamQuestionsCubit cubit, {
    String? questionId,
  }) {
    Navigator.of(context).pushNamed(
      RouteNames.examQuestionFormScreen,
      arguments: ExamQuestionFormArgs(cubit: cubit, questionId: questionId),
    );
  }
}
