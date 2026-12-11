import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_text_form_field.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/data/models/lesson_quiz_model.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/args/lesson_quiz_args.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/lesson_quiz_cubit.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/lesson_quiz_state.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonQuizSettingsScreenContent extends StatefulWidget {
  const LessonQuizSettingsScreenContent({super.key});

  @override
  State<LessonQuizSettingsScreenContent> createState() =>
      _LessonQuizSettingsScreenContentState();
}

class _LessonQuizSettingsScreenContentState
    extends State<LessonQuizSettingsScreenContent> {
  late final TextEditingController _titleController;
  late final LessonQuizModel _initialExam;

  @override
  void initState() {
    super.initState();

    final LessonQuizState state = context.read<LessonQuizCubit>().state;

    _initialExam = state.exam;
    _titleController = TextEditingController(text: state.exam.title);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LessonQuizCubit, LessonQuizState>(
      builder: (BuildContext context, LessonQuizState state) {
        final LessonQuizCubit cubit = context.read<LessonQuizCubit>();
        final bool isBusy = state.isSaving;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (didPop) return;

            _handleBack(cubit);
          },
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                child: CustomScreenHeader(
                  title: 'إعدادات تدريب الحصة',
                  subtitle: 'إدارة المحتوى والساعات',
                  onBack: () => _handleBack(cubit),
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
                      CustomTextFormField(
                        controller: _titleController,
                        hintText: 'اكتب عنوان الامتحان',
                        labelText: 'اسم تدريب الحصة',
                        isRequired: true,
                        fillColor: ColorPalette.fieldFill,
                        borderColor: ColorPalette.fieldBorder,
                        focusedBorderColor: ColorPalette.teal200,
                        textStyle: AppTextStyle.font14CreamRegularTajawal(),
                        hintStyle: AppTextStyle.font13TextMutedRegularTajawal(),
                        labelStyle:
                            AppTextStyle.font13TextLightSemiBoldTajawal(),
                        cursorColor: ColorPalette.accent,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 16.h,
                        ),
                      ),
                      verticalSpace(14),
                      AppActionTile(
                        title: 'أسئلة التدريب',
                        subtitle: state.hasQuestions
                            ? LessonQuizModel.countLabel(state.questionsCount)
                            : 'لا توجد أسئلة',
                        icon: Icons.quiz_outlined,
                        onTap: () {
                          if (isBusy) return;

                          Navigator.of(context).pushNamed(
                            RouteNames.lessonQuizQuestionsScreen,
                            arguments: cubit,
                          );
                        },
                      ),
                      verticalSpace(18),
                      CustomButton(
                        text: state.isDraftMode
                            ? 'حفظ وإضافة التدريب للحصة'
                            : 'حفظ امتحان الحصة',
                        onPressed: isBusy
                            ? null
                            : () => _saveExam(context, cubit),
                        height: 52.h,
                        background: ColorPalette.accent,
                        foreground: ColorPalette.textPrimary,
                        borderRadius: 24.r,
                        textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
                      ),
                      verticalSpace(16),
                      const AppInfoCard(
                        title: 'تدريب قابل لإعادة المحاولة',
                        text: 'درجة واحدة لكل سؤال، ولا يُخصم عند المحاولة. تظهر النتيجة للطلاب فقط ولا تدخل سجل المدرس.',
                        color: ColorPalette.panelGlass,
                      ),
                      if (state.hasQuestions) ...[
                        verticalSpace(14),
                        AppActionTile(
                          title: 'إزالة تدريب الحصة',
                          subtitle: 'حذف الأسئلة والدرجات من هذه الحصة',
                          icon: Icons.remove_circle_outline_rounded,
                          titleColor: ColorPalette.error,
                          onTap: () {
                            if (!isBusy) _removeExam(context, cubit);
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleBack(LessonQuizCubit cubit) async {
    cubit.updateTitle(_titleController.text);

    if (cubit.state.exam == _initialExam) {
      if (mounted) Navigator.of(context).pop();
      return;
    }

    final LessonQuizUnsavedAction? action =
        await showLessonQuizUnsavedChangesDialog(context);

    if (!mounted || action == null) return;

    switch (action) {
      case LessonQuizUnsavedAction.save:
        await _saveExam(context, cubit);
      case LessonQuizUnsavedAction.discard:
        Navigator.of(context).pop();
      case LessonQuizUnsavedAction.resume:
        break;
    }
  }

  Future<void> _saveExam(BuildContext context, LessonQuizCubit cubit) async {
    cubit.updateTitle(_titleController.text);

    final LessonQuizSaveOutcome outcome = await cubit.saveExam();

    if (!context.mounted) return;

    switch (outcome) {
      case LessonQuizSaveOutcome.saved:
        showAppToast(context, message: 'تم حفظ تدريب الحصة');
        Navigator.of(context).pop(LessonQuizResult(exam: cubit.state.exam));
      case LessonQuizSaveOutcome.invalid:
        await showLessonQuizValidationDialog(context);
      case LessonQuizSaveOutcome.failure:
        showAppToast(
          context,
          message:
              cubit.state.errorMessage ??
              'تعذّر حفظ تدريب الحصة، حاول مرة أخرى',
          icon: Icons.error_outline_rounded,
        );
      case LessonQuizSaveOutcome.deleted:
        break;
    }
  }

  Future<void> _removeExam(BuildContext context, LessonQuizCubit cubit) async {
    final bool confirmed = await showLessonQuizRemoveDialog(context);

    if (!confirmed || !context.mounted) return;

    final LessonQuizSaveOutcome outcome = await cubit.removeExam();

    if (!context.mounted) return;

    if (outcome == LessonQuizSaveOutcome.deleted) {
      showAppToast(context, message: 'تم إزالة تدريب الحصة');
      Navigator.of(context).pop(const LessonQuizResult(exam: null));
      return;
    }

    showAppToast(
      context,
      message: cubit.state.errorMessage ?? 'تعذّر إزالة التدريب، حاول مرة أخرى',
      icon: Icons.error_outline_rounded,
    );
  }
}
