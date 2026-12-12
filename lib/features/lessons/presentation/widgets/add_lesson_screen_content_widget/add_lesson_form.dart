import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/add_lesson_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/add_lesson_pdf_picker_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/add_lesson_pdf_picker_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/add_lesson_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/add_lesson_screen_content_widget/add_lesson_form_fields.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lesson_dialogs/lesson_dialogs.dart';
import 'package:bta3_physia_admin/features/lessons_quiz/presentation/args/lesson_quiz_args.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddLessonForm extends StatelessWidget {
  const AddLessonForm({
    super.key,
    required this.courseTitle,
    required this.courseId,
    required this.isBusy,
    required this.isPublished,
    required this.onTitleChanged,
    required this.onSubtitleChanged,
    required this.onYoutubeChanged,
    required this.onTogglePublished,
    required this.onSave,
    required this.state,
  });

  final String courseTitle;
  final String courseId;

  final bool isBusy;
  final bool isPublished;

  final ValueChanged<String> onTitleChanged;
  final ValueChanged<String> onSubtitleChanged;
  final ValueChanged<String> onYoutubeChanged;

  final VoidCallback onTogglePublished;
  final VoidCallback onSave;
  final AddLessonState state;

  @override
  Widget build(BuildContext context) {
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
        verticalSpace(14),
        AddLessonFormFields(
          initialTitle: state.title,
          initialSubtitle: state.subtitle,
          initialYoutubeUrl: state.youtubeUrl,
          enabled: !isBusy,
          onTitleChanged: onTitleChanged,
          onSubtitleChanged: onSubtitleChanged,
          onYoutubeChanged: onYoutubeChanged,
        ),
        verticalSpace(16),
        BlocBuilder<AddLessonPdfPickerCubit, AddLessonPdfPickerState>(
          builder: (BuildContext context, AddLessonPdfPickerState pickerState) {
            final String fileName = pickerState.selectedFile?.name.trim() ?? '';

            return AppActionTile(
              title: 'مذكرة الحصة',
              subtitle: fileName.isEmpty ? 'لم يتم رفع مذكرة' : fileName,
              icon: Icons.description_outlined,
              onTap: () {
                if (state.isSubmitting) return;

                _handlePdfTap(context, pickerState);
              },
            );
          },
        ),
        verticalSpace(10),
        AppActionTile(
          title: 'امتحان الحصة',
          subtitle: 'إضافة الامتحان أو تعديل أسئلته',
          icon: Icons.quiz_outlined,
          onTap: () async {
            if (state.isSubmitting) return;

            await Navigator.of(context).pushNamed(
              RouteNames.lessonQuizSettingsScreen,
              arguments: LessonQuizSettingsArgs(courseId: courseId),
            );
          },
        ),
        verticalSpace(18),
        CustomButton(
          text: 'حفظ الحصة',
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
      ],
    );
  }

  Future<void> _handlePdfTap(
    BuildContext context,
    AddLessonPdfPickerState pickerState,
  ) async {
    final AddLessonPdfPickerCubit pickerCubit = context
        .read<AddLessonPdfPickerCubit>();

    if (pickerState.hasSelectedFile) {
      final LessonMemoAction? action = await showLessonMemoOptionsDialog(
        context,
        memoName: pickerState.selectedFile!.name,
      );

      if (!context.mounted || action == null) {
        return;
      }

      if (action == LessonMemoAction.remove) {
        final bool confirmed = await showLessonMemoRemoveConfirmDialog(context);

        if (!confirmed || !context.mounted) {
          return;
        }

        pickerCubit.removeSelectedFile();
        context.read<AddLessonCubit>().removePdf();

        return;
      }
    }

    await pickerCubit.pickPdfFile();
  }
}
