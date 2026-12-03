import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_text_form_field.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_draft.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_model.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_create_widget/exam_final_grade_card.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_dialogs/exam_dialogs.dart';
import 'package:bta3_physia_admin/features/grades/data/models/dummy_grades_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamCreateForm extends StatefulWidget {
  final bool comeFromManage;
  const ExamCreateForm({super.key, this.comeFromManage = false});

  @override
  State<ExamCreateForm> createState() => _ExamCreateFormState();
}

class _ExamCreateFormState extends State<ExamCreateForm> {
  late final TextEditingController _titleController;
  late final TextEditingController _durationController;
  late String _gradeId;
  late final ExamDraft _initialDraft;

  @override
  void initState() {
    super.initState();

    final ExamQuestionsState state = context.read<ExamQuestionsCubit>().state;

    _initialDraft = state.draft;
    _titleController = TextEditingController(text: state.draft.title);
    _durationController = TextEditingController(text: state.draft.durationText);
    _gradeId = state.draft.gradeId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;

        _handleBack();
      },
      child: BlocBuilder<ExamQuestionsCubit, ExamQuestionsState>(
        builder: (BuildContext context, ExamQuestionsState state) {
          final ExamQuestionsCubit cubit = context.read<ExamQuestionsCubit>();
          final bool isBusy = state.isSaving;
          final bool isPublished = state.isPublished;

          return Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                child: CustomScreenHeader(
                  title: state.isCreating ? 'إنشاء امتحان' : 'تعديل الامتحان',
                  subtitle: 'بيانات الامتحان وأسئلته',
                  onBack: _handleBack,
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
                        hintText: 'اكتب اسم الامتحان',
                        labelText: 'اسم الامتحان',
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
                        icon: Icons.school_outlined,
                        title: 'الصف الدراسي',
                        subtitle: _gradeId.trim().isEmpty
                            ? 'اختر الصف الدراسي'
                            : DummyGradesData.nameOf(_gradeId),
                        onTap: isBusy ? () {} : () => _pickGrade(cubit),
                      ),
                      verticalSpace(14),
                      CustomTextFormField(
                        controller: _durationController,
                        hintText: '٣٠',
                        labelText: 'مدة الامتحان بالدقائق',
                        keyboardType: TextInputType.number,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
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
                      verticalSpace(16),
                      AppActionTile(
                        icon: Icons.assignment_outlined,
                        title: 'أسئلة الامتحان',
                        subtitle: state.hasQuestions
                            ? ExamModel.countLabel(state.questionsCount)
                            : 'لا توجد أسئلة',
                        onTap: isBusy
                            ? () {}
                            : () => _openQuestions(context, cubit),
                      ),
                      verticalSpace(16),
                      ExamFinalGradeCard(totalScore: state.totalScore),
                      verticalSpace(18),
                      CustomSecondaryButton(
                        text: 'حفظ التغييرات',
                        onPressed: isBusy ? null : () => _save(cubit),
                        height: 52.h,
                        backgroundColor: ColorPalette.panelGlass,
                        borderColor: ColorPalette.fieldBorder,
                        borderWidth: 1,
                        borderRadius: 24.r,
                        foregroundColor: ColorPalette.textLight,
                        textStyle: AppTextStyle.font15TextLightBoldTajawal(),
                      ),
                      verticalSpace(10),
                      if (!widget.comeFromManage)
                        CustomButton(
                          text: isPublished ? 'إلغاء النشر' : 'نشر الامتحان',
                          onPressed: isBusy
                              ? null
                              : () => _save(cubit, publish: !isPublished),
                          height: 52.h,
                          background: isPublished
                              ? ColorPalette.panelGlass
                              : ColorPalette.accent,
                          foreground: isPublished
                              ? ColorPalette.textLight
                              : ColorPalette.textPrimary,
                          borderColor: isPublished
                              ? ColorPalette.fieldBorder
                              : null,
                          borderRadius: 24.r,
                          textStyle: isPublished
                              ? AppTextStyle.font16TextLightBoldTajawal()
                              : AppTextStyle.font16TextPrimaryBoldTajawal(),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  ExamDraft _currentDraft(ExamQuestionsCubit cubit) {
    return cubit.state.draft.copyWith(
      title: _titleController.text,
      gradeId: _gradeId,
      durationText: _durationController.text,
    );
  }

  bool _hasChanges(ExamQuestionsCubit cubit) {
    final ExamDraft current = _currentDraft(cubit);

    return current.title.trim() != _initialDraft.title.trim() ||
        current.gradeId != _initialDraft.gradeId ||
        current.durationText.trim() != _initialDraft.durationText.trim() ||
        !listEquals(current.questions, _initialDraft.questions);
  }

  Future<void> _handleBack() async {
    final ExamQuestionsCubit cubit = context.read<ExamQuestionsCubit>();

    if (!_hasChanges(cubit)) {
      Navigator.of(context).pop();
      return;
    }

    final ExamUnsavedAction? action = await showExamUnsavedChangesDialog(
      context,
    );

    if (!mounted || action == null) return;

    switch (action) {
      case ExamUnsavedAction.save:
        await _save(cubit);
      case ExamUnsavedAction.discard:
        Navigator.of(context).pop();
      case ExamUnsavedAction.resume:
        break;
    }
  }

  Future<void> _pickGrade(ExamQuestionsCubit cubit) async {
    final String? gradeId = await showExamGradeDialog(
      context,
      selectedGradeId: _gradeId,
    );

    if (!mounted || gradeId == null) return;

    setState(() {
      _gradeId = gradeId;
    });
    cubit.updateDraft(_currentDraft(cubit));
  }

  Future<void> _openQuestions(
    BuildContext context,
    ExamQuestionsCubit cubit,
  ) async {
    cubit.updateDraft(_currentDraft(cubit));

    await Navigator.of(context)
        .pushNamed(RouteNames.examQuestionsScreen, arguments: cubit);
  }

  Future<void> _save(ExamQuestionsCubit cubit, {bool? publish}) async {
    cubit.updateDraft(_currentDraft(cubit));

    final bool wasCreating = cubit.state.isCreating;
    final ExamSaveOutcome outcome = await cubit.save(publish: publish);

    if (!mounted) return;

    switch (outcome) {
      case ExamSaveOutcome.saved:
        showAppToast(
          context,
          message: _savedMessage(wasCreating: wasCreating, publish: publish),
        );
        Navigator.of(context).pop();
      case ExamSaveOutcome.invalidPublish:
        await showExamValidationDialog(context);
      case ExamSaveOutcome.editBlocked:
        await showExamEditBlockedDialog(context);
      case ExamSaveOutcome.failure:
        await showExamSaveErrorDialog(
          context,
          message: cubit.state.errorMessage,
        );
    }
  }

  String _savedMessage({required bool wasCreating, required bool? publish}) {
    if (publish == true) return 'تم نشر الامتحان';
    if (publish == false) return 'تم إلغاء نشر الامتحان';
    if (wasCreating) return 'تم حفظ الامتحان كغير منشور';

    return 'تم حفظ التغييرات';
  }
}
