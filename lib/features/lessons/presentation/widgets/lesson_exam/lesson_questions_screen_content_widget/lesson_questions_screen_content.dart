import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_exam_model.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/args/lesson_args.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/lesson_exam_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/lesson_exam_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lesson_exam/lesson_questions_screen_content_widget/question_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonQuestionsScreenContent extends StatelessWidget {
  const LessonQuestionsScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LessonExamCubit, LessonExamState>(
      builder: (BuildContext context, LessonExamState state) {
        final LessonExamCubit cubit = context.read<LessonExamCubit>();

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: CustomScreenHeader(
                title: 'أسئلة التدريب',
                subtitle: 'الأسئلة والإجابات والدرجات',
                onBack: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 28.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!state.hasQuestions) ...[
                      Text(
                        state.isDraftMode
                            ? 'لم تتم إضافة تدريب'
                            : 'لم تتم إضافة أسئلة',
                        style: AppTextStyle.font20TextLightBoldTajawal(),
                      ),
                      verticalSpace(12),
                      const AppNoticeCard(
                        title: 'أضف أول سؤال',
                        message: 'كل سؤال يحتاج اختيارات وإجابة صحيحة ودرجة.',
                        icon: Icons.quiz_outlined,
                      ),
                      verticalSpace(16),
                      _addQuestionButton(context, cubit),
                      verticalSpace(16),
                    ] else ...[
                      Text(
                        LessonExamModel.countLabel(state.questionsCount),
                        style: AppTextStyle.font18TextLightBoldTajawal(),
                      ),
                      verticalSpace(12),
                      _addQuestionButton(context, cubit),
                      verticalSpace(16),
                      ListView.separated(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemBuilder: (context, index) => QuestionCard(
                          index: index,
                          question: state.exam.questions[index],
                          onTap: () => _openQuestion(
                            context,
                            cubit,
                            questionId: state.exam.questions[index].id,
                          ),
                        ),
                        separatorBuilder: (context, index) => verticalSpace(10),
                        itemCount: state.exam.questions.length,
                      ),

                      verticalSpace(16),
                    ],
                    CustomSecondaryButton(
                      text: 'العودة لإعدادات التدريب',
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

  Widget _addQuestionButton(BuildContext context, LessonExamCubit cubit) {
    return CustomButton(
      text: '+ إضافة سؤال',
      onPressed: () => _openQuestion(context, cubit),
      height: 52.h,
      background: ColorPalette.accent,
      foreground: ColorPalette.textPrimary,
      borderRadius: 24.r,
      textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
    );
  }

  void _openQuestion(
    BuildContext context,
    LessonExamCubit cubit, {
    String? questionId,
  }) {
    Navigator.of(context).pushNamed(
      RouteNames.lessonQuestionFormScreen,
      arguments: LessonQuestionFormArgs(cubit: cubit, questionId: questionId),
    );
  }
}
