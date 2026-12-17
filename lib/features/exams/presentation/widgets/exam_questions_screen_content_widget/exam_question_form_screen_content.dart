import 'dart:io';

import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_text_form_field.dart';
import 'package:bta3_physia_admin/features/exams/domain/entities/exam_question_entity.dart';
import 'package:bta3_physia_admin/features/exams/domain/exam_question_image_file.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_dialogs/exam_dialogs.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_questions_screen_content_widget/exam_question_image.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_questions_screen_content_widget/answer_option_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const List<String> _optionLabels = <String>['أ', 'ب', 'ج', 'د'];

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
  late final ExamQuestionEntity? _existingQuestion;

  late final String _initialText;
  late final List<String> _initialOptions;
  late final int _initialCorrectIndex;
  late final String _initialScore;
  late final String _initialImageUrl;

  late int _correctIndex;
  ExamImageAttachment? _pickedImage;
  bool _removeExistingImage = false;
  bool _isDeleting = false;

  bool get _isEditing => _existingQuestion != null;

  @override
  void initState() {
    super.initState();

    final ExamQuestionsCubit cubit = context.read<ExamQuestionsCubit>();
    _existingQuestion = _findQuestion(cubit.state);

    _questionId =
        _existingQuestion?.questionId ??
        'draft-question-${DateTime.now().microsecondsSinceEpoch}';

    _textController = TextEditingController(
      text: _existingQuestion?.questionText ?? '',
    );

    _optionControllers = List<TextEditingController>.generate(
      _optionLabels.length,
      (int index) => TextEditingController(
        text:
            _existingQuestion != null &&
                index < _existingQuestion.choices.length
            ? _existingQuestion.choices[index]
            : '',
      ),
    );

    _scoreController = TextEditingController(
      text: _existingQuestion?.degree.toString() ?? '',
    );

    _correctIndex = _existingQuestion?.correctChoiceIndex ?? -1;

    _initialText = _textController.text;
    _initialOptions = _optionControllers
        .map((TextEditingController controller) => controller.text)
        .toList(growable: false);
    _initialCorrectIndex = _correctIndex;
    _initialScore = _scoreController.text;
    _initialImageUrl = _existingQuestion?.imageUrl ?? '';
  }

  ExamQuestionEntity? _findQuestion(ExamQuestionsState state) {
    final String? questionId = widget.questionId;

    if (questionId == null) return null;

    if (state is! ExamQuestionsSuccess) return null;

    for (final ExamQuestionEntity question in state.questions) {
      if (question.questionId == questionId) {
        return question;
      }
    }

    return null;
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

  bool get _hasExistingImage {
    return _initialImageUrl.trim().isNotEmpty && !_removeExistingImage;
  }

  bool get _hasImage {
    return _pickedImage != null || _hasExistingImage;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;

        _handleBack();
      },
      child: AbsorbPointer(
        absorbing: _isDeleting,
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
                    _buildImageSection(),
                    if (_hasImage) ...[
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
                          labelText: 'الاختيار ${_optionLabels[index]}',
                          fillColor: ColorPalette.fieldFill,
                          borderColor: ColorPalette.fieldBorder,
                          focusedBorderColor: ColorPalette.teal200,
                          textStyle: AppTextStyle.font14CreamRegularTajawal(),
                          hintStyle:
                              AppTextStyle.font13TextMutedRegularTajawal(),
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
                          index < _optionLabels.length;
                          index++
                        ) ...[
                          if (index > 0) horizontalSpace(10),
                          Expanded(
                            child: AnswerOptionChip(
                              label: _optionLabels[index],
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
                          : 'الإجابة الصحيحة: ${_optionLabels[_correctIndex]}',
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
      ),
    );
  }

  Widget _buildImageSection() {
    final ExamImageAttachment? pickedImage = _pickedImage;

    // local image
    if (pickedImage != null) {
      return ExamQuestionImage(imageUrl: pickedImage.path, onTap: _pickImage);
    }

    // http image
    if (_hasExistingImage) {
      return ExamQuestionImage(imageUrl: _initialImageUrl, onTap: _pickImage);
    }

    // empty holder
    return ExamQuestionImage(imageUrl: '', onTap: _pickImage);
  }

  bool get _hasChanges {
    if (_textController.text != _initialText) return true;
    if (_correctIndex != _initialCorrectIndex) return true;
    if (_scoreController.text.trim() != _initialScore.trim()) return true;
    if (_pickedImage != null || _removeExistingImage) return true;

    for (int index = 0; index < _optionControllers.length; index++) {
      if (_optionControllers[index].text != _initialOptions[index]) {
        return true;
      }
    }

    return false;
  }

  Future<void> _handleBack() async {
    if (_isDeleting) return;

    if (!_hasChanges) {
      Navigator.of(context).pop();
      return;
    }

    final ExamUnsavedAction? action =
        await showExamQuestionUnsavedChangesDialog(context);

    if (!mounted || action == null) return;

    switch (action) {
      case ExamUnsavedAction.save:
        await _saveQuestion();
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
      _pickedImage = attachment;
      _removeExistingImage = false;
    });
  }

  Future<void> _removeImage() async {
    final bool confirmed = await showExamQuestionImageRemoveDialog(context);

    if (!confirmed || !mounted) return;

    setState(() {
      if (_pickedImage != null) {
        _pickedImage = null;
      } else {
        _removeExistingImage = true;
      }
    });
  }

  Future<void> _saveQuestion() async {
    if (!_isValid) {
      await showExamQuestionValidationDialog(context);
      return;
    }

    final ExamQuestionsCubit cubit = context.read<ExamQuestionsCubit>();
    final ExamQuestionsState state = cubit.state;

    if (state is ExamQuestionsSuccess && !state.canEdit) {
      await showExamEditBlockedDialog(context);
      return;
    }

    final ExamQuestionImageFile? imageFile = await _buildImageFile();

    if (!mounted) return;

    final ExamQuestionEntity question = _buildQuestion();
    final ExamQuestionEntity? existing = _existingQuestion;

    if (existing == null) {
      cubit.addQuestion(question: question, image: imageFile);
      showAppToast(context, message: 'تمت إضافة السؤال');
      Navigator.of(context).pop();
      return;
    }

    await cubit.updateQuestion(
      question: question,
      image: imageFile,
      removeCurrentImage: _removeExistingImage,
    );

    if (!mounted) return;

    showAppToast(
      context,
      message: 'تم تحديث السؤال — احفظ التغييرات من قائمة الأسئلة',
    );
    Navigator.of(context).pop();
  }

  Future<void> _deleteQuestion() async {
    final ExamQuestionEntity? existing = _existingQuestion;

    if (existing == null) {
      Navigator.of(context).pop();
      return;
    }

    final ExamQuestionsCubit cubit = context.read<ExamQuestionsCubit>();
    final ExamQuestionsState state = cubit.state;

    if (state is ExamQuestionsSuccess && !state.canEdit) {
      await showExamEditBlockedDialog(context);
      return;
    }

    final bool confirmed = await showExamQuestionDeleteDialog(context);

    if (!confirmed || !mounted) return;

    setState(() => _isDeleting = true);

    try {
      await cubit.deleteQuestion(questionId: existing.questionId);
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }

    if (!mounted) return;

    final ExamQuestionsState updatedState = cubit.state;

    if (updatedState is ExamQuestionsSuccess &&
        updatedState.operationError != null) {
      await showExamSaveErrorDialog(
        context,
        message: updatedState.operationError!.message,
      );
      return;
    }

    showAppToast(context, message: 'تم حذف السؤال');
    Navigator.of(context).pop();
  }

  Future<ExamQuestionImageFile?> _buildImageFile() async {
    final ExamImageAttachment? pickedImage = _pickedImage;

    if (pickedImage == null) return null;

    final Uint8List bytes = await File(pickedImage.path).readAsBytes();

    if (!mounted) return null;

    return ExamQuestionImageFile(
      name: pickedImage.name,
      sizeInBytes: pickedImage.sizeBytes,
      bytes: bytes,
      path: pickedImage.path,
    );
  }

  ExamQuestionEntity _buildQuestion() {
    final ExamQuestionEntity? existing = _existingQuestion;

    return ExamQuestionEntity(
      questionId: _questionId,
      examId: existing?.examId ?? '',
      questionText: _textController.text.trim(),
      degree: int.tryParse(_scoreController.text.trim()) ?? 0,
      choices: List<String>.unmodifiable(
        _optionControllers.map(
          (TextEditingController controller) => controller.text.trim(),
        ),
      ),
      correctChoiceIndex: _correctIndex == -1 ? null : _correctIndex,
      imageUrl: _removeExistingImage
          ? null
          : _pickedImage?.path ?? existing?.imageUrl,
      imageStoragePath: _removeExistingImage
          ? null
          : existing?.imageStoragePath,
      createdAt: existing?.createdAt,
      updatedAt: existing?.updatedAt,
    );
  }

  bool get _isValid {
    final int degree = int.tryParse(_scoreController.text.trim()) ?? 0;

    final List<String> options = _optionControllers
        .map((TextEditingController controller) => controller.text.trim())
        .toList(growable: false);

    return _textController.text.trim().isNotEmpty &&
        degree > 0 &&
        options.every((String option) => option.isNotEmpty) &&
        _correctIndex >= 0 &&
        _correctIndex < options.length;
  }
}
