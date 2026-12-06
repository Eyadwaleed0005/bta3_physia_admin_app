import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_text_form_field.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_data/course_cover_picker.dart';
import 'package:bta3_physia_admin/features/exams/data/models/dummy_exams_data.dart';
import 'package:bta3_physia_admin/features/exams/data/models/exam_model.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_dialogs/exam_dialogs.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/lesson_quiz_question_form_screen_content_widget/answer_option_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamQuestionFormScreenContent extends StatefulWidget {
  const ExamQuestionFormScreenContent({super.key, this.questionId});

  final String? questionId;

  @override
  State<ExamQuestionFormScreenContent> createState() =>
      _ExamQuestionFormScreenContentState();
}

class _ExamQuestionFormScreenContentState
    extends State<ExamQuestionFormScreenContent> {
  late final TextEditingController _textController;
  late final List<TextEditingController> _optionControllers;
  late final TextEditingController _scoreController;
  late final String _questionId;
  late final bool _isEditing;
  late String _imagePath;
  late int _correctIndex;
  late final String _initialText;
  late final List<String> _initialOptions;
  late final String _initialImagePath;
  late final int _initialCorrectIndex;
  late final String _initialScore;

  @override
  void initState() {
    super.initState();

    final ExamQuestionsCubit cubit = context.read<ExamQuestionsCubit>();
    final ExamQuestionModel? existing = widget.questionId == null
        ? null
        : cubit.state.questionById(widget.questionId!);

    _isEditing = existing != null;
    _questionId = existing?.id ?? DummyExamsData.newQuestionId();
    _textController = TextEditingController(text: existing?.text ?? '');
    _optionControllers = List<TextEditingController>.generate(
      ExamQuestionModel.optionLabels.length,
      (int index) => TextEditingController(
        text: existing != null && index < existing.options.length
            ? existing.options[index]
            : '',
      ),
    );
    _scoreController = TextEditingController(
      text: existing?.score.toString() ?? '',
    );
    _imagePath = existing?.imagePath ?? '';
    _correctIndex = existing?.correctIndex ?? -1;
    _initialText = _textController.text;
    _initialOptions = _optionControllers
        .map((TextEditingController controller) => controller.text)
        .toList(growable: false);
    _initialImagePath = _imagePath;
    _initialCorrectIndex = _correctIndex;
    _initialScore = _scoreController.text;
  }

  @override
  void dispose() {
    _textController.dispose();

    for (final TextEditingController controller in _optionControllers) {
      controller.dispose();
    }

    _scoreController.dispose();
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
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            child: CustomScreenHeader(
              title: 'سؤال الامتحان العام',
              subtitle: '٤ اختيارات وإجابة صحيحة واحدة',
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
                    controller: _textController,
                    hintText: 'اكتب نص السؤال',
                    labelText: 'نص السؤال',
                    maxLines: 3,
                    fillColor: ColorPalette.fieldFill,
                    borderColor: ColorPalette.fieldBorder,
                    focusedBorderColor: ColorPalette.teal200,
                    textStyle: AppTextStyle.font14CreamRegularTajawal(),
                    hintStyle: AppTextStyle.font13TextMutedRegularTajawal(),
                    labelStyle: AppTextStyle.font13TextLightSemiBoldTajawal(),
                    cursorColor: ColorPalette.accent,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 16.h,
                    ),
                  ),
                  verticalSpace(16),
                  CourseCoverPicker(
                    coverAsset: _imagePath,
                    onTap: _pickImage,
                    emptyTitle: 'إضافة صورة للسؤال',
                    emptySubtitle: 'صورة كاملة أو رسم توضيحي · JPG أو PNG',
                  ),
                  if (_imagePath.trim().isNotEmpty) ...[
                    verticalSpace(6),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: _removeImage,
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          size: 22.r,
                          color: ColorPalette.error,
                        ),
                        label: Text(
                          'حذف صورة السؤال',
                          style: AppTextStyle.font14TextMutedRegularTajawal()
                              .copyWith(color: ColorPalette.error),
                        ),
                      ),
                    ),
                  ],
                  verticalSpace(16),
                  for (
                    int index = 0;
                    index < _optionControllers.length;
                    index++
                  )
                    Padding(
                      padding: EdgeInsets.only(bottom: 14.h),
                      child: CustomTextFormField(
                        controller: _optionControllers[index],
                        hintText: 'اكتب الاختيار',
                        labelText:
                            'الاختيار ${ExamQuestionModel.optionLabels[index]}',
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
                    ),
                  Text(
                    'الإجابة الصحيحة',
                    style: AppTextStyle.font13TextLightSemiBoldTajawal(),
                  ),
                  verticalSpace(10),
                  Row(
                    children: [
                      for (
                        int index = 0;
                        index < ExamQuestionModel.optionLabels.length;
                        index++
                      ) ...[
                        if (index > 0) horizontalSpace(10),
                        Expanded(
                          child: AnswerOptionChip(
                            label: ExamQuestionModel.optionLabels[index],
                            isSelected: _correctIndex == index,
                            onTap: () {
                              setState(() {
                                _correctIndex = index;
                              });
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                  verticalSpace(8),
                  Text(
                    _correctIndex == -1
                        ? 'لم تحدد إجابة'
                        : 'الإجابة الصحيحة: '
                              '${ExamQuestionModel.optionLabels[_correctIndex]}',
                    style: AppTextStyle.font12TextMutedRegularTajawal(),
                  ),
                  verticalSpace(16),
                  CustomTextFormField(
                    controller: _scoreController,
                    hintText: 'اكتب عدد الدرجات',
                    labelText: 'درجة السؤال',
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    fillColor: ColorPalette.fieldFill,
                    borderColor: ColorPalette.fieldBorder,
                    focusedBorderColor: ColorPalette.teal200,
                    textStyle: AppTextStyle.font14CreamRegularTajawal(),
                    hintStyle: AppTextStyle.font13TextMutedRegularTajawal(),
                    labelStyle: AppTextStyle.font13TextLightSemiBoldTajawal(),
                    cursorColor: ColorPalette.accent,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 16.h,
                    ),
                  ),
                  verticalSpace(18),
                  CustomButton(
                    text: 'حفظ السؤال',
                    onPressed: _saveQuestion,
                    height: 52.h,
                    background: ColorPalette.accent,
                    foreground: ColorPalette.textPrimary,
                    borderRadius: 24.r,
                    textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
                  ),
                  verticalSpace(10),
                  CustomSecondaryButton(
                    text: 'إلغاء',
                    onPressed: () => Navigator.of(context).pop(),
                    height: 52.h,
                    backgroundColor: ColorPalette.panelGlass,
                    borderColor: ColorPalette.fieldBorder,
                    borderWidth: 1,
                    borderRadius: 24.r,
                    foregroundColor: ColorPalette.textLight,
                    textStyle: AppTextStyle.font15TextLightBoldTajawal(),
                  ),
                  if (_isEditing) ...[
                    verticalSpace(14),
                    AppActionTile(
                      title: 'حذف هذا السؤال',
                      subtitle: 'حذف السؤال وصورته فقط',
                      icon: Icons.link_off_rounded,
                      titleColor: ColorPalette.error,
                      onTap: _deleteQuestion,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool get _hasChanges {
    if (_textController.text != _initialText) return true;
    if (_imagePath != _initialImagePath) return true;
    if (_correctIndex != _initialCorrectIndex) return true;
    if (_scoreController.text.trim() != _initialScore.trim()) return true;

    for (int index = 0; index < _optionControllers.length; index++) {
      if (_optionControllers[index].text != _initialOptions[index]) {
        return true;
      }
    }

    return false;
  }

  Future<void> _handleBack() async {
    if (!_hasChanges) {
      Navigator.of(context).pop();
      return;
    }

    final ExamUnsavedAction? action =
        await showExamQuestionUnsavedChangesDialog(context);

    if (!mounted || action == null) return;

    switch (action) {
      case ExamUnsavedAction.save:
        _saveQuestion();
      case ExamUnsavedAction.discard:
        Navigator.of(context).pop();
      case ExamUnsavedAction.resume:
        break;
    }
  }

  Future<void> _pickImage() async {
    final ExamImageAttachment? attachment = await showExamQuestionImagePicker(
      context,
    );

    if (attachment == null || !mounted) return;

    setState(() {
      _imagePath = attachment.path;
    });
  }

  Future<void> _removeImage() async {
    final bool confirmed = await showExamQuestionImageRemoveDialog(context);

    if (!confirmed || !mounted) return;

    setState(() {
      _imagePath = '';
    });
  }

  void _saveQuestion() {
    final List<String> options = _optionControllers
        .map((TextEditingController controller) => controller.text.trim())
        .toList(growable: false);
    final ExamQuestionModel question = ExamQuestionModel(
      id: _questionId,
      text: _textController.text.trim(),
      imagePath: _imagePath,
      options: options,
      correctIndex: _correctIndex,
      score: int.tryParse(_scoreController.text.trim()) ?? 0,
    );

    if (!question.isValid) {
      showExamQuestionValidationDialog(context);
      return;
    }

    context.read<ExamQuestionsCubit>().upsertQuestion(question);
    showAppToast(
      context,
      message: _isEditing ? 'تم تحديث السؤال' : 'تمت إضافة السؤال',
    );
    Navigator.of(context).pop();
  }

  Future<void> _deleteQuestion() async {
    final bool confirmed = await showExamQuestionDeleteDialog(context);

    if (!confirmed || !mounted) return;

    context.read<ExamQuestionsCubit>().deleteQuestion(_questionId);
    showAppToast(context, message: 'تم حذف السؤال');
    Navigator.of(context).pop();
  }
}
