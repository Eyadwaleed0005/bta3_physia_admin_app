import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/app_validator.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/edit_lesson_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/edit_lesson_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/edit_lesson_screen_content_widget/edit_lesson_form_fields.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lesson_dialogs/lesson_dialogs.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lesson_status_badge.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/args/lesson_quiz_args.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EditLessonForm extends StatelessWidget {
  const EditLessonForm({
    super.key,
    required this.courseTitle,
    required this.courseId,
    required this.lessonId,
    required this.pdfFileName,
    required this.isBusy,
    required this.isPublished,
    required this.onTitleChanged,
    required this.onSubtitleChanged,
    required this.onYoutubeChanged,
    required this.onTogglePublished,
    required this.onSave,
    this.onDelete,
    required this.state,
  });

  final String courseTitle;
  final String courseId;
  final String lessonId;

  final String pdfFileName;

  final bool isBusy;
  final bool isPublished;

  final ValueChanged<String> onTitleChanged;
  final ValueChanged<String> onSubtitleChanged;
  final ValueChanged<String> onYoutubeChanged;

  final VoidCallback onTogglePublished;
  final VoidCallback onSave;
  final VoidCallback? onDelete;
  final EditLessonState state;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? deleteLesson = onDelete;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          courseTitle.trim().isEmpty ? 'بيانات الحصة' : courseTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyle.font18TextLightBoldTajawal(),
        ),
        verticalSpace(8),
        LessonStatusBadge(isPublished: isPublished),
        verticalSpace(14),
        EditLessonFormFields(
          initialTitle: state.title,
          initialSubtitle: state.subtitle,
          initialYoutubeUrl: state.youtubeUrl,
          enabled: !isBusy,
          onTitleChanged: onTitleChanged,
          onSubtitleChanged: onSubtitleChanged,
          onYoutubeChanged: onYoutubeChanged,
        ),
        verticalSpace(16),
        AppActionTile(
          title: 'مذكرة الحصة',
          subtitle: pdfFileName.isEmpty ? 'لم يتم رفع مذكرة' : pdfFileName,
          icon: Icons.description_outlined,
          onTap: () {
            if (state.isActionInProgress) return;

            _handlePdfTap(context, state);
          },
        ),
        verticalSpace(10),
        AppActionTile(
          title: 'امتحان الحصة',
          subtitle: 'إضافة الامتحان أو تعديل أسئلته',
          icon: Icons.quiz_outlined,
          onTap: () async {
            if (state.isActionInProgress) return;

            await Navigator.of(context).pushNamed(
              RouteNames.lessonQuizSettingsScreen,
              arguments: LessonQuizSettingsArgs(
                courseId: courseId,
                lessonId: lessonId,
              ),
            );
          },
        ),
        verticalSpace(18),
        CustomButton(
          text: 'حفظ التغييرات',
          onPressed: isBusy ? null : onSave,
          height: 52.h,
          background: ColorPalette.accent,
          borderWidth: 1,
          borderRadius: 24.r,
          foreground: ColorPalette.textBlack,
          textStyle: AppTextStyle.font15TextLightBoldTajawal(),
        ),
        verticalSpace(16),
        const AppInfoCard(
          title: 'إتاحة الحصة',
          text: 'شرط الحصة إتاحة الكورس. تظهر للطلاب بعد نشر الحصة والكورس.',
          color: ColorPalette.panelGlass,
        ),
        verticalSpace(14),
        AppActionTile(
          title: isPublished ? 'منشور' : 'غير منشور',
          subtitle: isPublished
              ? 'ستظهر الحصة للطلاب بعد حفظ التغييرات.'
              : 'لن تظهر الحصة للطلاب بعد حفظ التغييرات.',
          icon: isPublished
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
          onTap: () {
            if (isBusy) return;

            onTogglePublished();
          },
        ),
        if (deleteLesson != null) ...[
          verticalSpace(10),
          AppActionTile(
            title: 'حذف الحصة',
            subtitle: 'حذف الحصة وملف PDF',
            icon: Icons.link_off_rounded,
            titleColor: ColorPalette.error,
            onTap: deleteLesson,
          ),
        ],
      ],
    );
  }

  Future<void> _handlePdfTap(
    BuildContext context,
    EditLessonState state,
  ) async {
    if (state.hasCurrentPdf) {
      final LessonMemoAction? action = await showLessonMemoOptionsDialog(
        context,
        memoName: state.displayedPdfFileName,
      );

      if (!context.mounted || action == null) {
        return;
      }

      if (action == LessonMemoAction.remove) {
        final bool confirmed = await showLessonMemoRemoveConfirmDialog(context);

        if (!confirmed || !context.mounted) {
          return;
        }

        final EditLessonCubit cubit = context.read<EditLessonCubit>();

        if (state.hasReplacementPdf) {
          cubit.removeReplacementPdf();
        } else {
          cubit.removeExistingPdf();
        }

        return;
      }
    }

    final LessonAttachment? attachment = await showLessonMemoPicker(context);

    if (attachment == null || !context.mounted) {
      return;
    }

    final String? validationError = AppValidator.lessonPdfFile(
      fileName: attachment.name,
      extension: null,
      sizeInBytes: attachment.sizeBytes,
      path: attachment.path,
    );

    if (validationError != null) {
      showAppToast(
        context,
        message: validationError,
        icon: Icons.error_outline_rounded,
      );

      return;
    }

    context.read<EditLessonCubit>().selectReplacementPdf(
      EditLessonPdfFile(
        name: attachment.name,
        path: attachment.path,
        sizeInBytes: attachment.sizeBytes,
      ),
    );
  }
}
