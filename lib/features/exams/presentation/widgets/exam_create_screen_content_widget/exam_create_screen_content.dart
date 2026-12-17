import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/features/exams/domain/entities/exam_draft_entity.dart';
import 'package:bta3_physia_admin/features/exams/presentation/args/exam_args.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/add_exam_cubit.dart';
import 'package:bta3_physia_admin/features/exams/presentation/cubit/add_exam_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_create_screen_content_widget/exam_create_form.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_create_screen_content_widget/exam_create_state/exams_create_empty_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_create_screen_content_widget/exam_create_state/exams_create_failure_state.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_create_screen_content_widget/exam_create_state/exams_create_loading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExamCreateScreenContent extends StatelessWidget {
  const ExamCreateScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddExamCubit, AddExamState>(
      builder: (BuildContext context, AddExamState state) {
        final AddExamCubit cubit = context.read<AddExamCubit>();

        return switch (state) {
          AddExamLoading() => const ExamsCreateLoadingState(),
          AddExamEmpty() => ExamsCreateEmptyState(
            message: 'فعّل صفًا دراسيًا من صفحة الصفوف ثم أعد المحاولة لإنشاء امتحان.',
            noticeTitle: 'لا توجد صفوف مفعّلة',
            onRetry: cubit.retry,
          ),
          AddExamError(:final error) => ExamsCreateFailureState(
            message: error.message,
            onRetry: cubit.retry,
          ),
          AddExamSuccess(:final grades) => ExamCreateForm(
            grades: grades,
            isEditing: false,
            initialExamName: '',
            initialGradeId: '',
            initialDurationMinutes: 0,
            initialIsPublished: false,
            isBusy: false,
            onSave:
                (
                  String examName,
                  String gradeId,
                  int durationMinutes,
                  bool isPublished,
                  bool goToQuestions,
                ) {
                  return _openCreateQuestions(
                    context,
                    cubit: cubit,
                    examName: examName,
                    gradeId: gradeId,
                    durationMinutes: durationMinutes,
                    isPublished: isPublished,
                  );
                },
          ),
        };
      },
    );
  }

  Future<void> _openCreateQuestions(
    BuildContext context, {
    required AddExamCubit cubit,
    required String examName,
    required String gradeId,
    required int durationMinutes,
    required bool isPublished,
  }) async {
    final ExamDraftEntity draft = cubit.createDraft(
      examName: examName,
      gradeId: gradeId,
      durationMinutes: durationMinutes,
      isPublished: isPublished,
    );

    final Object? created = await Navigator.of(context).pushNamed(
      RouteNames.examQuestionsScreen,
      arguments: ExamQuestionsArgs(examDraft: draft),
    );

    if (!context.mounted) return;

    if (created == true) {
      Navigator.of(context).pop(true);
    }
  }
}
