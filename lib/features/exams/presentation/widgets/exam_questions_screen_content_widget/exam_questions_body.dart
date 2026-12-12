import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/features/exams/domain/entities/exam_question_entity.dart';
import 'package:bta3_physia_admin/features/exams/presentation/args/exam_args.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_questions_screen_content_widget/exam_final_grade_card.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_dialogs/exam_dialogs.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_questions_screen_content_widget/exam_question_card.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_questions_screen_content_widget/exam_question_state/exams_question_failure_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_questions_screen_content_widget/exam_question_state/exams_question_loading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamQuestionsBody extends StatelessWidget {
  const ExamQuestionsBody({
    super.key,
    required this.cubit,
    required this.state,
  });

  final ExamQuestionsCubit cubit;
  final ExamQuestionsState state;

  @override
  Widget build(BuildContext context) {
    final ExamQuestionsState currentState = state;

    if (currentState is ExamQuestionsLoading) {
      return const ExamsQuestionLoadingState();
    }

    if (currentState is ExamQuestionsError) {
      return ExamsQuestionFailureState(
        message: currentState.error.message,
        onRetry: cubit.retry,
      );
    }

    final List<ExamQuestionEntity> questions = switch (currentState) {
      ExamQuestionsSuccess(:final questions) => questions,
      _ => const <ExamQuestionEntity>[],
    };

    final bool isCreatingExam =
        currentState is! ExamQuestionsSuccess || currentState.isCreatingExam;
    final bool isOperating =
        currentState is ExamQuestionsSuccess && currentState.isOperating;
    final bool canAddQuestion = currentState is ExamQuestionsSuccess
        ? currentState.canAddQuestion
        : !isOperating;
    final bool canSave =
        currentState is ExamQuestionsSuccess &&
        (currentState.isCreatingExam
            ? currentState.canSaveExam
            : currentState.canSaveChanges);
    final int totalDegrees = currentState is ExamQuestionsSuccess
        ? currentState.totalDegrees
        : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomButton(
          text: '+ إضافة سؤال',
          onPressed: canAddQuestion ? () => _openQuestion(context) : null,
          height: 52.h,
          background: ColorPalette.accent,
          foreground: ColorPalette.textPrimary,
          borderRadius: 24.r,
          textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
        ),
        verticalSpace(16),
        if (questions.isEmpty)
          const AppNoticeCard(
            title: 'لا توجد أسئلة بعد',
            message: 'أضف سؤالًا واحدًا على الأقل ثم احفظ الامتحان.',
            icon: Icons.quiz_outlined,
          )
        else
          ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            itemCount: questions.length,
            separatorBuilder: (BuildContext context, int index) =>
                verticalSpace(10),
            itemBuilder: (BuildContext context, int index) {
              final ExamQuestionEntity question = questions[index];

              return ExamQuestionCard(
                index: index,
                question: question,
                onTap: () =>
                    _openQuestion(context, questionId: question.questionId),
              );
            },
          ),
        verticalSpace(16),
        ExamFinalGradeCard(totalScore: totalDegrees),
        verticalSpace(18),
        CustomButton(
          text: isCreatingExam ? 'حفظ الامتحان' : 'حفظ التغييرات',
          onPressed: canSave
              ? () => saveExamQuestions(
                  context,
                  cubit,
                  isCreatingExam: isCreatingExam,
                )
              : null,
          height: 52.h,
          background: ColorPalette.accent,
          foreground: ColorPalette.textPrimary,
          borderRadius: 24.r,
          textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
        ),
      ],
    );
  }

  void _openQuestion(BuildContext context, {String? questionId}) {
    Navigator.of(context).pushNamed(
      RouteNames.examQuestionFormScreen,
      arguments: ExamQuestionFormArgs(cubit: cubit, questionId: questionId),
    );
  }
}

Future<void> saveExamQuestions(
  BuildContext context,
  ExamQuestionsCubit cubit, {
  required bool isCreatingExam,
}) async {
  final ExamQuestionsState current = cubit.state;

  if (current is! ExamQuestionsSuccess) return;

  if (isCreatingExam) {
    if (!current.canSaveExam) {
      await showExamValidationDialog(context);
      return;
    }

    await cubit.saveExam();
  } else {
    if (!current.canSaveChanges) {
      await showExamValidationDialog(context);
      return;
    }

    await cubit.saveChanges();
  }

  if (!context.mounted) return;

  final ExamQuestionsState updated = cubit.state;

  if (updated is! ExamQuestionsSuccess) return;

  if (updated.operationSucceeded) {
    showAppToast(
      context,
      message: isCreatingExam ? 'تم إنشاء الامتحان' : 'تم حفظ التغييرات',
    );

    if (isCreatingExam) {
      Navigator.of(context).pop(true);
      return;
    }

    Navigator.of(context).popUntil(
      (Route<dynamic> route) =>
          route.settings.name == RouteNames.examManageScreen,
    );
    return;
  }

  final error = updated.operationError;

  if (error != null) {
    showExamSaveErrorDialog(context, message: error.message);
    cubit.clearOperationResult();
  }
}
