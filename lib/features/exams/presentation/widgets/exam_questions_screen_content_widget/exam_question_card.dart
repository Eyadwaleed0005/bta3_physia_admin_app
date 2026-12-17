import 'package:bta3_physia_admin/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/features/exams/domain/entities/exam_question_entity.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/lesson_quiz_questions_screen_content_widget/meta_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamQuestionCard extends StatelessWidget {
  const ExamQuestionCard({
    super.key,
    required this.index,
    required this.question,
    required this.onTap,
  });

  final int index;
  final ExamQuestionEntity question;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(20.r);
    final String correctChoice = question.correctChoice?.trim() ?? '';

    return Material(
      color: ColorPalette.fieldFill,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: ColorPalette.fieldBorder, width: 1.w),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32.r,
                height: 32.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ColorPalette.panelGlass,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: ColorPalette.fieldBorder,
                    width: 1.w,
                  ),
                ),
                child: Text(
                  toArabicNumbers(index + 1),
                  style: AppTextStyle.font14TextLightBoldTajawal(),
                ),
              ),
              horizontalSpace(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      question.questionText.trim().isEmpty
                          ? 'سؤال مصوّر'
                          : question.questionText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.font14TextLightBoldTajawal(),
                    ),
                    verticalSpace(8),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 6.h,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        MetaChip(
                          label: correctChoice.isEmpty
                              ? 'لم تُحدد الإجابة الصحيحة'
                              : 'الإجابة الصحيحة: $correctChoice',
                          highlighted: correctChoice.isNotEmpty,
                        ),
                        MetaChip(
                          label: '${toArabicNumbers(question.degree)} درجة',
                        ),
                        if (question.hasImage)
                          const MetaChip(
                            label: 'صورة',
                            icon: Icons.image_outlined,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              horizontalSpace(8),
              Icon(
                Icons.edit_outlined,
                size: 20.r,
                color: ColorPalette.teal200,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
