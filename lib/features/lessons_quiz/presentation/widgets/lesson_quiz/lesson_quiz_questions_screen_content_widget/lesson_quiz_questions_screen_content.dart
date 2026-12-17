import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_dialog.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_entity.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/args/lesson_quiz_args.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/lesson_quiz_cubit.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/lesson_quiz_state.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/lesson_quiz_questions_state/lesson_quiz_questions_empty_state.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/lesson_quiz_questions_state/lesson_quiz_questions_failure_state.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/lesson_quiz_questions_state/lesson_quiz_questions_loading_state.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/lesson_quiz_questions_state/lesson_quiz_questions_success_state.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/lesson_quiz_dialogs/lesson_quiz_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonQuizQuestionsScreenContent extends StatelessWidget {
  const LessonQuizQuestionsScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<LessonQuizCubit, LessonQuizState>(
      listenWhen: (LessonQuizState previous, LessonQuizState current) {
        return previous.actionStatus != current.actionStatus;
      },
      listener: _onActionStateChanged,
      child: BlocBuilder<LessonQuizCubit, LessonQuizState>(
        builder: (BuildContext context, LessonQuizState state) {
          final LessonQuizCubit cubit = context.read<LessonQuizCubit>();

          final String? hint = state.countQuestionsWithoutAnswer > 0
              ? 'أكمل الإجابة الصحيحة لـ ${toArabicNumbers(state.countQuestionsWithoutAnswer)} سؤال'
              : !state.hasUnsavedChanges
              ? 'كل الإجابات محفوظة'
              : null;

          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (bool didPop, Object? result) {
              if (didPop) return;

              _handleBack(context, cubit);
            },
            child: AbsorbPointer(
              absorbing: state.isActionInProgress,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 12.h,
                    ),
                    child: CustomScreenHeader(
                      title: 'أسئلة التدريب',
                      subtitle:
                          'اختر الإجابة الصحيحة لكل سؤال ثم احفظ الاختبار',
                      onBack: () => _handleBack(context, cubit),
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
                          if (state.isPageReady) ...[
                            verticalSpace(14),
                            CustomButton(
                              text: '+ إضافة سؤال',
                              onPressed: state.isActionInProgress
                                  ? null
                                  : () => _openCreateQuestion(context, cubit),
                              height: 52.h,
                              background: ColorPalette.accent,
                              foreground: ColorPalette.textPrimary,
                              borderRadius: 24.r,
                              textStyle:
                                  AppTextStyle.font16TextPrimaryBoldTajawal(),
                            ),
                          ],
                          verticalSpace(16),
                          _buildBody(context, cubit, state),
                          if (state.isPageReady && state.hasQuestions) ...[
                            verticalSpace(16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (hint != null) ...[
                                  Text(
                                    hint,
                                    textAlign: TextAlign.center,
                                    style:
                                        AppTextStyle.font15TextMutedRegularTajawal(),
                                  ),
                                  verticalSpace(10),
                                ],
                                CustomButton(
                                  text: 'حفظ الاختبار',
                                  onPressed: state.canSaveAnswers
                                      ? cubit.saveAnswers
                                      : null,
                                  height: 52.h,
                                  background: ColorPalette.accent,
                                  foreground: ColorPalette.textPrimary,
                                  borderRadius: 24.r,
                                  textStyle:
                                      AppTextStyle.font16TextPrimaryBoldTajawal(),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    LessonQuizCubit cubit,
    LessonQuizState state,
  ) {
    return switch (state.pageStatus) {
      LessonQuizPageStatus.initial ||
      LessonQuizPageStatus.loading => const LessonQuizQuestionsLoadingState(),
      LessonQuizPageStatus.failure => LessonQuizQuestionsFailureState(
        message: state.pageError?.message ?? 'تعذّر تحميل أسئلة التدريب',
        onRetry: cubit.retry,
      ),
      LessonQuizPageStatus.success when !state.hasQuestions =>
        const LessonQuizQuestionsEmptyState(),
      LessonQuizPageStatus.success => LessonQuizQuestionsSuccessState(
        questions: state.exam.questions,
        selectedChoiceIndexes: state.selectedCorrectChoiceIndexes,
        isBusy: state.isActionInProgress,
        deletingQuestionId: state.deletingQuestionId,
        onChoiceSelected: (LessonQuizQuestionEntity question, int choiceIndex) {
          cubit.selectCorrectChoice(
            questionId: question.questionId,
            choiceIndex: choiceIndex,
          );
        },
        onEditTap: (LessonQuizQuestionEntity question) {
          _openEditQuestion(context, question);
        },
        onDeleteTap: (LessonQuizQuestionEntity question) {
          _deleteQuestion(context, cubit, question.questionId);
        },
      ),
    };
  }

  void _onActionStateChanged(BuildContext context, LessonQuizState state) {
    final LessonQuizCubit cubit = context.read<LessonQuizCubit>();

    if (state.actionType == LessonQuizActionType.saveAnswers) {
      if (state.hasActionSuccess) {
        showAppToast(context, message: 'تم حفظ إجابات الاختبار');
      } else if (state.hasActionFailure) {
        showAppToast(
          context,
          message: state.actionError?.message ?? 'تعذّر حفظ إجابات الاختبار',
          icon: Icons.error_outline_rounded,
        );
      } else {
        return;
      }

      cubit.clearActionFeedback();
      return;
    }

    if (state.actionType == LessonQuizActionType.deleteQuestion) {
      if (state.hasActionSuccess) {
        showAppToast(context, message: 'تم حذف السؤال');
      } else if (state.hasActionFailure) {
        showAppToast(
          context,
          message: state.actionError?.message ?? 'تعذّر حذف السؤال',
          icon: Icons.error_outline_rounded,
        );
      } else {
        return;
      }

      cubit.clearActionFeedback();
    }
  }

  void _openCreateQuestion(BuildContext context, LessonQuizCubit cubit) {
    Navigator.of(context).pushNamed(
      RouteNames.lessonQuizQuestionCreateScreen,
      arguments: LessonQuizQuestionCreateArgs(
        lessonId: cubit.state.exam.lessonId,
      ),
    );
  }

  void _openEditQuestion(
    BuildContext context,
    LessonQuizQuestionEntity question,
  ) {
    Navigator.of(context).pushNamed(
      RouteNames.lessonQuizQuestionEditScreen,
      arguments: LessonQuizQuestionEditArgs(question: question),
    );
  }

  Future<void> _deleteQuestion(
    BuildContext context,
    LessonQuizCubit cubit,
    String questionId,
  ) async {
    final bool confirmed = await showLessonQuizQuestionDeleteDialog(context);

    if (!confirmed || !context.mounted) return;

    cubit.deleteQuestion(questionId: questionId);
  }

  Future<void> _handleBack(BuildContext context, LessonQuizCubit cubit) async {
    final LessonQuizState state = cubit.state;

    if (state.isActionInProgress) return;

    if (!state.hasUnsavedChanges) {
      Navigator.of(context).pop();
      return;
    }

    final bool? discardChanges = await CustomDialog.showConfirm(
      context,
      title: 'تغييرات غير محفوظة',
      subtitle: 'راجع البيانات قبل المتابعة',
      body: const AppInfoCard(
        title: 'الإجابات لم تُحفظ',
        text: 'إذا عدت الآن، ستفقد الإجابات الصحيحة التي اخترتها ولم تحفظها.',
        color: ColorPalette.panelGlass,
      ),
      primaryText: 'العودة بدون حفظ',
      secondaryText: 'متابعة التعديل',
      primaryButtonColor: ColorPalette.accent,
    );

    if (!context.mounted) return;

    if (discardChanges == true) Navigator.of(context).pop();
  }
}
