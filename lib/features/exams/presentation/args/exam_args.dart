import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_questions_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/exam_manage_cubit.dart';

class ExamSettingsArgs {
  const ExamSettingsArgs({this.examId, this.comeFromManage});

  final String? examId;
  final bool? comeFromManage;
}

class ExamQuestionFormArgs {
  const ExamQuestionFormArgs({required this.cubit, this.questionId});

  final ExamQuestionsCubit cubit;
  final String? questionId;
}

class ExamAttemptDetailsArgs {
  const ExamAttemptDetailsArgs({required this.cubit, required this.attemptId});

  final ExamManageCubit cubit;
  final String attemptId;
}
