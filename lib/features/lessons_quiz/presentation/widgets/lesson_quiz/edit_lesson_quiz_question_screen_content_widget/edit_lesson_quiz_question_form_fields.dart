import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/custom_text_form_field.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_questions_screen_content_widget/exam_question_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const List<String> _optionLabels = <String>['أ', 'ب', 'ج', 'د'];

class EditLessonQuizQuestionFormFields extends StatefulWidget {
  const EditLessonQuizQuestionFormFields({
    super.key,
    required this.initialQuestionText,
    required this.initialChoices,
    required this.initialDegree,
    required this.imageUrl,
    required this.hasImage,
    required this.enabled,
    required this.onQuestionTextChanged,
    required this.onChoiceChanged,
    required this.onDegreeChanged,
    required this.onPickImage,
    required this.onRemoveImage,
  });

  final String initialQuestionText;
  final List<String> initialChoices;
  final String initialDegree;

  final String imageUrl;
  final bool hasImage;

  final bool enabled;

  final ValueChanged<String> onQuestionTextChanged;
  final void Function(int index, String value) onChoiceChanged;
  final ValueChanged<String> onDegreeChanged;

  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;

  @override
  State<EditLessonQuizQuestionFormFields> createState() =>
      _EditLessonQuizQuestionFormFieldsState();
}

class _EditLessonQuizQuestionFormFieldsState
    extends State<EditLessonQuizQuestionFormFields> {
  late final TextEditingController _questionController;
  late final List<TextEditingController> _choiceControllers;
  late final TextEditingController _degreeController;

  @override
  void initState() {
    super.initState();

    _questionController = TextEditingController(
      text: widget.initialQuestionText,
    );
    _choiceControllers = List<TextEditingController>.generate(
      _optionLabels.length,
      (int index) => TextEditingController(
        text: index < widget.initialChoices.length
            ? widget.initialChoices[index]
            : '',
      ),
    );
    _degreeController = TextEditingController(text: widget.initialDegree);
  }

  @override
  void dispose() {
    _questionController.dispose();
    _degreeController.dispose();

    for (final TextEditingController controller in _choiceControllers) {
      controller.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomTextFormField(
          controller: _questionController,
          hintText: 'اكتب نص السؤال',
          labelText: 'نص السؤال',
          maxLines: 3,
          enabled: widget.enabled,
          onChanged: widget.onQuestionTextChanged,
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
        AbsorbPointer(
          absorbing: !widget.enabled,
          child: ExamQuestionImage(
            imageUrl: widget.imageUrl,
            onTap: widget.onPickImage,
          ),
        ),
        if (widget.hasImage) ...[
          verticalSpace(6),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: widget.enabled ? widget.onRemoveImage : null,
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 22.r,
                color: ColorPalette.error,
              ),
              label: Text(
                'حذف صورة السؤال',
                style: AppTextStyle.font14TextMutedRegularTajawal().copyWith(
                  color: ColorPalette.error,
                ),
              ),
            ),
          ),
        ],
        verticalSpace(16),
        for (int index = 0; index < _choiceControllers.length; index++)
          Padding(
            padding: EdgeInsets.only(bottom: 14.h),
            child: CustomTextFormField(
              controller: _choiceControllers[index],
              hintText: 'اكتب الاختيار',
              labelText: 'الاختيار ${_optionLabels[index]}',
              enabled: widget.enabled,
              onChanged: (String value) {
                widget.onChoiceChanged(index, value);
              },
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
          ),
        CustomTextFormField(
          controller: _degreeController,
          hintText: 'اكتب درجة السؤال',
          labelText: 'درجة السؤال',
          enabled: widget.enabled,
          keyboardType: TextInputType.number,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          onChanged: widget.onDegreeChanged,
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
      ],
    );
  }
}