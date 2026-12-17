import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_text_form_field.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_data/course_cover_picker.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/dummy_lessons_data.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/data/models/lesson_quiz_model.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/cubit/lesson_quiz_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lesson_dialogs/lesson_dialogs.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz_dialogs.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/lesson_quiz_question_form_screen_content_widget/answer_option_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonQuizQuestionFormScreenContent extends StatefulWidget {
  const LessonQuizQuestionFormScreenContent({super.key, this.questionId});

  final String? questionId;

  @override
  State<LessonQuizQuestionFormScreenContent> createState() =>
      _LessonQuizQuestionFormScreenContentState();
}

class _LessonQuizQuestionFormScreenContentState
    extends State<LessonQuizQuestionFormScreenContent> {
  late final TextEditingController _textController;
  late final List<TextEditingController> _optionControllers;
  late final String _questionId;
  late final bool _isEditing;
  late final int _score;
  late String _imagePath;
  late int _correctIndex;
  late final String _initialText;
  late final List<String> _initialOptions;
  late final String _initialImagePath;
  late final int _initialCorrectIndex;

  @override
  void initState() {
    super.initState();

    final LessonQuizCubit cubit = context.read<LessonQuizCubit>();
    final LessonQuizQuestionModel? existing = widget.questionId == null
        ? null
        : cubit.state.questionById(widget.questionId!);

    _isEditing = existing != null;
    _questionId = existing?.id ?? DummyLessonsData.newQuestionId();
    _textController = TextEditingController(text: existing?.text ?? '');
    _optionControllers = List<TextEditingController>.generate(
      LessonQuizQuestionModel.optionLabels.length,
      (int index) => TextEditingController(
        text: existing != null && index < existing.options.length
            ? existing.options[index]
            : '',
      ),
    );
    _imagePath = existing?.imagePath ?? '';
    _correctIndex = existing?.correctIndex ?? -1;
    _score = existing?.score ?? 1;
    _initialText = _textController.text;
    _initialOptions = _optionControllers
        .map((TextEditingController controller) => controller.text)
        .toList(growable: false);
    _initialImagePath = _imagePath;
    _initialCorrectIndex = _correctIndex;
  }

  @override
  void dispose() {
    _textController.dispose();

    for (final TextEditingController controller in _optionControllers) {
      controller.dispose();
    }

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
              title: 'إضافة وتعديل سؤال',
              subtitle: 'اختيار من متعدد',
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
                  Text(
                    'صورة السؤال (اختياري)',
                    style: AppTextStyle.font13TextLightSemiBoldTajawal(),
                  ),
                  verticalSpace(8),
                  CourseCoverPicker(
                    coverAsset: _imagePath,
                    onTap: _pickImage,
                    emptyTitle: 'إضافة صورة للسؤال',
                    emptySubtitle: 'صورة كاملة أو رسم توضيحي · PNG أو JPG',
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
                            'الاختيار ${LessonQuizQuestionModel.optionLabels[index]}',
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
                    'اختر الإجابة الصحيحة',
                    style: AppTextStyle.font13TextLightSemiBoldTajawal(),
                  ),
                  verticalSpace(10),
                  Row(
                    children: [
                      for (
                        int index = 0;
                        index < LessonQuizQuestionModel.optionLabels.length;
                        index++
                      ) ...[
                        if (index > 0) horizontalSpace(10),
                        Expanded(
                          child: AnswerOptionChip(
                            label: LessonQuizQuestionModel.optionLabels[index],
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
                              '${LessonQuizQuestionModel.optionLabels[_correctIndex]}',
                    style: AppTextStyle.font12TextMutedRegularTajawal(),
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
                  verticalSpace(16),
                  const AppInfoCard(
                    title: 'درجة السؤال',
                    text: 'درجة واحدة لكل سؤال في تدريب الحصة.',
                    color: ColorPalette.panelGlass,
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

    final LessonQuizUnsavedAction? action =
        await showLessonQuizUnsavedChangesDialog(context);

    if (!mounted || action == null) return;

    switch (action) {
      case LessonQuizUnsavedAction.save:
        _saveQuestion();
      case LessonQuizUnsavedAction.discard:
        Navigator.of(context).pop();
      case LessonQuizUnsavedAction.resume:
        break;
    }
  }

  Future<void> _pickImage() async {
    final LessonAttachment? attachment = await showLessonImagePicker(
      context,
      target: LessonImageTarget.questionImage,
    );

    if (attachment == null || !mounted) return;

    setState(() {
      _imagePath = attachment.path;
    });
  }

  Future<void> _removeImage() async {
    final bool confirmed = await showLessonQuizQuestionImageRemoveDialog(
      context,
    );

    if (!confirmed || !mounted) return;

    setState(() {
      _imagePath = '';
    });
  }

  void _saveQuestion() {
    final String text = _textController.text.trim();
    final List<String> options = _optionControllers
        .map((TextEditingController controller) => controller.text.trim())
        .toList(growable: false);

    if (text.isEmpty) {
      showAppToast(
        context,
        message: 'أضف نص السؤال',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    if (options.any((String option) => option.isEmpty)) {
      showAppToast(
        context,
        message: 'أكمل الاختيارات الأربعة',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    if (_correctIndex < 0) {
      showAppToast(
        context,
        message: 'اختر الإجابة الصحيحة',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    context.read<LessonQuizCubit>().upsertQuestion(
      LessonQuizQuestionModel(
        id: _questionId,
        text: text,
        imagePath: _imagePath,
        options: options,
        correctIndex: _correctIndex,
        score: _score,
      ),
    );

    showAppToast(
      context,
      message: _isEditing ? 'تم تحديث السؤال' : 'تمت إضافة السؤال',
    );
    Navigator.of(context).pop();
  }

  Future<void> _deleteQuestion() async {
    final bool confirmed = await showLessonQuizQuestionDeleteDialog(context);

    if (!confirmed || !mounted) return;

    context.read<LessonQuizCubit>().deleteQuestion(_questionId);
    showAppToast(context, message: 'تم حذف السؤال');
    Navigator.of(context).pop();
  }
}
