import 'package:bta3_physia_admin/features/exams/domain/entities/exam_draft_entity.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_results_cubit.dart';

class ExamSettingsArgs {
  const ExamSettingsArgs({required this.examId});

  final String examId;
}

class ExamQuestionsArgs {
  const ExamQuestionsArgs({this.examId, this.examDraft})
    : assert(
        examId != null || examDraft != null,
        'Provide an exam id or a draft.',
      );

  final String? examId;

  final ExamDraftEntity? examDraft;
}

class ExamQuestionFormArgs {
  const ExamQuestionFormArgs({required this.cubit, this.questionId});

  final ExamQuestionsCubit cubit;
  final String? questionId;
}

class ExamAttemptDetailsArgs {
  const ExamAttemptDetailsArgs({required this.cubit, required this.attemptId});

  final ExamResultsCubit cubit;
  final String attemptId;
}
