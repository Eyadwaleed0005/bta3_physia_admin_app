import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/domain/entities/lesson_quiz_question_entity.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/widgets/lesson_quiz/lesson_quiz_questions_screen_content_widget/question_card.dart';
import 'package:flutter/material.dart';

class LessonQuizQuestionsSuccessState extends StatelessWidget {
  const LessonQuizQuestionsSuccessState({
    super.key,
    required this.questions,
    required this.selectedChoiceIndexes,
    required this.isBusy,
    required this.deletingQuestionId,
    required this.onChoiceSelected,
    required this.onEditTap,
    required this.onDeleteTap,
  });

  final List<LessonQuizQuestionEntity> questions;
  final Map<String, int> selectedChoiceIndexes;
  final bool isBusy;
  final String? deletingQuestionId;

  final void Function(LessonQuizQuestionEntity question, int choiceIndex)
  onChoiceSelected;
  final ValueChanged<LessonQuizQuestionEntity> onEditTap;
  final ValueChanged<LessonQuizQuestionEntity> onDeleteTap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemBuilder: (BuildContext context, int index) {
        final LessonQuizQuestionEntity question = questions[index];

        return QuestionCard(
          index: index,
          question: question,
          selectedChoiceIndex: selectedChoiceIndexes[question.questionId],
          isBusy: isBusy,
          isDeleting: deletingQuestionId == question.questionId,
          onChoiceSelected: (int choiceIndex) {
            onChoiceSelected(question, choiceIndex);
          },
          onEdit: () => onEditTap(question),
          onDelete: () => onDeleteTap(question),
        );
      },
      separatorBuilder: (BuildContext context, int index) =>
          verticalSpace(10),
      itemCount: questions.length,
    );
  }
}