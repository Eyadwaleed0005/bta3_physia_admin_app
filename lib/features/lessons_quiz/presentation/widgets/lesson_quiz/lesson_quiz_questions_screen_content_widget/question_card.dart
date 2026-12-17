import 'package:bta3_physia_admin/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_entity.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/lesson_quiz_questions_screen_content_widget/card_action.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/lesson_quiz_questions_screen_content_widget/choice_row.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/lesson_quiz_questions_screen_content_widget/meta_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.index,
    required this.question,
    required this.selectedChoiceIndex,
    required this.isBusy,
    required this.isDeleting,
    required this.onChoiceSelected,
    required this.onEdit,
    required this.onDelete,
  });

  final int index;
  final LessonQuizQuestionEntity question;
  final int? selectedChoiceIndex;
  final bool isBusy;
  final bool isDeleting;
  final ValueChanged<int> onChoiceSelected;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(20.r);

    return Material(
      color: ColorPalette.fieldFill,
      borderRadius: radius,
      child: Container(
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: ColorPalette.fieldBorder, width: 1.w),
        ),
        child: AbsorbPointer(
          absorbing: isBusy,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    'السؤال ${toArabicNumbers(index + 1)}',
                    style: AppTextStyle.font14TextLightBoldTajawal(),
                  ),
                  horizontalSpace(8),
                  MetaChip(
                    label: '${toArabicNumbers(question.degree)} درجة',
                    highlighted: true,
                  ),
                  const Spacer(),
                  if (isDeleting)
                    SizedBox(
                      width: 16.r,
                      height: 16.r,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: ColorPalette.teal200,
                      ),
                    )
                  else ...[
                    CardAction(
                      label: 'حذف',
                      color: ColorPalette.error,
                      onTap: onDelete,
                    ),
                    CardAction(
                      label: 'تعديل',
                      color: ColorPalette.teal200,
                      onTap: onEdit,
                    ),
                  ],
                ],
              ),
              verticalSpace(10),
              Text(
                question.questionText,
                style: AppTextStyle.font14TextLightBoldTajawal(),
              ),
              verticalSpace(6),
              for (
                int choiceIndex = 0;
                choiceIndex < question.choices.length;
                choiceIndex++
              )
                ChoiceRow(
                  text: question.choices[choiceIndex],
                  isSelected: selectedChoiceIndex == choiceIndex,
                  onTap: () => onChoiceSelected(choiceIndex),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
