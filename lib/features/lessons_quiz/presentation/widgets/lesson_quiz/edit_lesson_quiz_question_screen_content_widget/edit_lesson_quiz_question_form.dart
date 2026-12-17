import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/edit_lesson_quiz_question_screen_content_widget/edit_lesson_quiz_question_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EditLessonQuizQuestionForm extends StatelessWidget {
  const EditLessonQuizQuestionForm({
    super.key,
    required this.initialQuestionText,
    required this.initialChoices,
    required this.initialDegree,
    required this.imageUrl,
    required this.hasImage,
    required this.isBusy,
    required this.onQuestionTextChanged,
    required this.onChoiceChanged,
    required this.onDegreeChanged,
    required this.onPickImage,
    required this.onRemoveImage,
    required this.onSave,
    required this.onCancel,
  });

  final String initialQuestionText;
  final List<String> initialChoices;
  final String initialDegree;

  final String imageUrl;
  final bool hasImage;

  final bool isBusy;

  final ValueChanged<String> onQuestionTextChanged;
  final void Function(int index, String value) onChoiceChanged;
  final ValueChanged<String> onDegreeChanged;

  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;

  final VoidCallback onSave;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        EditLessonQuizQuestionFormFields(
          initialQuestionText: initialQuestionText,
          initialChoices: initialChoices,
          initialDegree: initialDegree,
          imageUrl: imageUrl,
          hasImage: hasImage,
          enabled: !isBusy,
          onQuestionTextChanged: onQuestionTextChanged,
          onChoiceChanged: onChoiceChanged,
          onDegreeChanged: onDegreeChanged,
          onPickImage: onPickImage,
          onRemoveImage: onRemoveImage,
        ),
        verticalSpace(18),
        CustomButton(
          text: 'حفظ السؤال',
          onPressed: isBusy ? null : onSave,
          height: 52.h,
          background: ColorPalette.accent,
          foreground: ColorPalette.textPrimary,
          borderRadius: 24.r,
          textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
        ),
        verticalSpace(10),
        CustomSecondaryButton(
          text: 'إلغاء',
          onPressed: isBusy ? null : onCancel,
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
          text:
              'تُضاف درجة السؤال إلى مجموع درجات تدريب الحصة. '
              'تُحدد الإجابة الصحيحة من قائمة الأسئلة بعد حفظ السؤال.',
          color: ColorPalette.panelGlass,
        ),
      ],
    );
  }
}
