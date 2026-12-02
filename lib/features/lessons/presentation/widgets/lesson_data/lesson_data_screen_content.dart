import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_text_form_field.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_data/course_cover_picker.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_draft.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_exam_model.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/args/lesson_args.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/lessons_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/lessons_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lesson_dialogs/lesson_dialogs.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lesson_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonDataScreenContent extends StatefulWidget {
  const LessonDataScreenContent({super.key});

  @override
  State<LessonDataScreenContent> createState() =>
      _LessonDataScreenContentState();
}

class _LessonDataScreenContentState extends State<LessonDataScreenContent> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _videoController;
  late LessonDraft _draft;
  late bool _published;

  @override
  void initState() {
    super.initState();

    final LessonsState state = context.read<LessonsCubit>().state;

    _draft = state.draft ?? const LessonDraft();
    _published = state.selectedLesson?.isPublished ?? true;
    _nameController = TextEditingController(text: _draft.title);
    _descriptionController = TextEditingController(text: _draft.description);
    _videoController = TextEditingController(text: _draft.videoUrl);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LessonsCubit, LessonsState>(
      builder: (BuildContext context, LessonsState state) {
        final LessonsCubit cubit = context.read<LessonsCubit>();
        final bool isBusy = state.isSaving;
        final bool isCreating = state.isCreatingLesson;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (didPop) return;

            _handleBack(cubit);
          },
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                child: CustomScreenHeader(
                  title: 'بيانات الحصة',
                  subtitle: 'الحصة تابعة للكورس الحالي',
                  onBack: () => _handleBack(cubit),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 28.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.courseTitle.trim().isEmpty
                            ? 'بيانات الحصة'
                            : state.courseTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.font18TextLightBoldTajawal(),
                      ),
                      if (!isCreating && state.selectedLesson != null) ...[
                        verticalSpace(8),
                        LessonStatusBadge(isPublished: _published),
                      ],
                      verticalSpace(14),
                      CourseCoverPicker(
                        coverAsset: _draft.coverAsset,
                        onTap: () {
                          if (!isBusy) _pickCover();
                        },
                        emptyTitle: 'إضافة صورة الحصة',
                        emptySubtitle: 'حدّد صورة PNG أو JPG',
                      ),
                      verticalSpace(18),
                      CustomTextFormField(
                        controller: _nameController,
                        hintText: 'اسم الحصة',
                        labelText: 'اسم الحصة',
                        isRequired: true,
                        fillColor: ColorPalette.fieldFill,
                        borderColor: ColorPalette.fieldBorder,
                        focusedBorderColor: ColorPalette.teal200,
                        textStyle: AppTextStyle.font14CreamRegularTajawal(),
                        hintStyle: AppTextStyle.font13TextMutedRegularTajawal(),
                        labelStyle:
                            AppTextStyle.font13TextLightSemiBoldTajawal(),
                        cursorColor: ColorPalette.accent,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 16.h,
                        ),
                      ),
                      verticalSpace(14),
                      CustomTextFormField(
                        controller: _descriptionController,
                        hintText: 'اكتب وصف الحصة',
                        labelText: 'وصف الحصة',
                        maxLines: 3,
                        fillColor: ColorPalette.fieldFill,
                        borderColor: ColorPalette.fieldBorder,
                        focusedBorderColor: ColorPalette.teal200,
                        textStyle: AppTextStyle.font14CreamRegularTajawal(),
                        hintStyle: AppTextStyle.font13TextMutedRegularTajawal(),
                        labelStyle:
                            AppTextStyle.font13TextLightSemiBoldTajawal(),
                        cursorColor: ColorPalette.accent,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 16.h,
                        ),
                      ),
                      verticalSpace(14),
                      CustomTextFormField(
                        controller: _videoController,
                        hintText: 'https://...',
                        labelText: 'رابط الفيديو',
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.left,
                        keyboardType: TextInputType.url,
                        fillColor: ColorPalette.fieldFill,
                        borderColor: ColorPalette.fieldBorder,
                        focusedBorderColor: ColorPalette.teal200,
                        textStyle: AppTextStyle.font14CreamRegularTajawal(),
                        hintStyle: AppTextStyle.font13TextMutedRegularTajawal(),
                        labelStyle:
                            AppTextStyle.font13TextLightSemiBoldTajawal(),
                        cursorColor: ColorPalette.accent,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 16.h,
                        ),
                      ),
                      verticalSpace(6),
                      Text(
                        'رابط YouTube أساسي. تحقق من صلاحية الفيديو قبل نشر الحصة.',
                        textAlign: TextAlign.start,
                        style: AppTextStyle.font11TextMutedRegularTajawal(),
                      ),
                      verticalSpace(16),
                      AppActionTile(
                        title: 'مذكرة الحصة',
                        subtitle: _draft.hasMemo
                            ? _draft.memoName
                            : 'لم يتم رفع مذكرة',
                        icon: Icons.description_outlined,
                        onTap: () {
                          if (!isBusy) _openMemo();
                        },
                      ),
                      verticalSpace(10),
                      AppActionTile(
                        title: 'امتحان الحصة',
                        subtitle: _draft.hasExam
                            ? '${LessonExamModel.countLabel(_draft.questionsCount)} '
                                  '· تعديل الأسئلة'
                            : 'إضافة الامتحان أو تعديل أسئلته',
                        icon: Icons.quiz_outlined,
                        onTap: () {
                          if (!isBusy) _openExam(cubit);
                        },
                      ),
                      verticalSpace(18),
                      CustomSecondaryButton(
                        text: isCreating ? 'حفظ الحصة' : 'حفظ التغييرات',
                        onPressed: isBusy ? null : () => _saveChanges(cubit),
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
                        title: 'إتاحة الحصة',
                        text: 'شرط الحصة إتاحة الكورس. تظهر للطلاب بعد نشر الحصة والكورس.',
                        color: ColorPalette.panelGlass,
                      ),
                      verticalSpace(14),
                      AppActionTile(
                        title: _published ? 'منشور' : 'غير منشور',
                        subtitle: _published
                            ? 'ستظهر الحصة للطلاب بعد حفظ التغييرات.'
                            : 'لن تظهر الحصة للطلاب بعد حفظ التغييرات.',
                        icon: _published
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        onTap: () {
                          if (isBusy) return;

                          setState(() {
                            _published = !_published;
                          });
                        },
                      ),
                      if (!isCreating) ...[
                        verticalSpace(10),
                        AppActionTile(
                          title: 'حذف الحصة',
                          subtitle: 'حذف الحصة وPDF والتدريب',
                          icon: Icons.link_off_rounded,
                          titleColor: ColorPalette.error,
                          onTap: () {
                            if (!isBusy) _deleteLesson(cubit);
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleBack(LessonsCubit cubit) async {
    if (!_hasChanges(cubit)) {
      if (mounted) Navigator.of(context).pop();
      return;
    }

    final LessonUnsavedAction? action = await showLessonUnsavedChangesDialog(
      context,
    );

    if (!mounted || action == null) return;

    switch (action) {
      case LessonUnsavedAction.save:
        await _saveChanges(cubit);
      case LessonUnsavedAction.discard:
        Navigator.of(context).pop();
      case LessonUnsavedAction.resume:
        break;
    }
  }

  bool _hasChanges(LessonsCubit cubit) {
    final LessonDraft current = _currentDraft();
    final LessonModel? lesson = cubit.state.selectedLesson;

    if (lesson == null) {
      return current != const LessonDraft() || !_published;
    }

    return current != LessonDraft.fromLesson(lesson) ||
        _published != lesson.isPublished;
  }

  LessonDraft _currentDraft() {
    return _draft.copyWith(
      title: _nameController.text,
      description: _descriptionController.text,
      videoUrl: _videoController.text,
    );
  }

  Future<void> _pickCover() async {
    final LessonAttachment? attachment = await showLessonImagePicker(
      context,
      target: LessonImageTarget.lessonCover,
    );

    if (attachment == null || !mounted) return;

    setState(() {
      _draft = _draft.copyWith(coverAsset: attachment.path);
    });
    context.read<LessonsCubit>().updateDraft(_currentDraft());
  }

  Future<void> _openMemo() async {
    if (_draft.hasMemo) {
      final LessonMemoAction? action = await showLessonMemoOptionsDialog(
        context,
        memoName: _draft.memoName,
      );

      if (!mounted || action == null) return;

      if (action == LessonMemoAction.remove) {
        final bool confirmed = await showLessonMemoRemoveConfirmDialog(context);

        if (!confirmed || !mounted) return;

        setState(() {
          _draft = _draft.copyWith(clearMemo: true);
        });
        context.read<LessonsCubit>().updateDraft(_currentDraft());
        showAppToast(context, message: 'تمت إزالة المذكرة');
        return;
      }
    }

    final LessonAttachment? attachment = await showLessonMemoPicker(context);

    if (attachment == null || !mounted) return;

    setState(() {
      _draft = _draft.copyWith(
        memoName: attachment.name,
        memoPath: attachment.path,
      );
    });
    context.read<LessonsCubit>().updateDraft(_currentDraft());
    showAppToast(context, message: 'تم إرفاق المذكرة');
  }

  Future<void> _openExam(LessonsCubit cubit) async {
    cubit.updateDraft(_currentDraft());

    final String? courseId = cubit.state.courseId;
    final LessonDraft? draft = cubit.state.draft;

    if (courseId == null || draft == null) return;

    final Object? resultValue = await Navigator.of(context).pushNamed(
      RouteNames.lessonExamSettingsScreen,
      arguments: LessonExamSettingsArgs(
        courseId: courseId,
        exam: draft.exam,
        lessonId: cubit.state.isCreatingLesson
            ? null
            : cubit.state.selectedLesson?.id,
        lessonTitle: draft.title,
      ),
    );

    if (!mounted) return;

    final LessonExamResult? result = resultValue is LessonExamResult
        ? resultValue
        : null;

    if (cubit.state.isCreatingLesson) {
      if (result == null || !result.didChange) return;

      setState(() {
        _draft = result.exam == null
            ? _draft.copyWith(clearExam: true)
            : _draft.copyWith(exam: result.exam);
      });
      cubit.updateDraft(_currentDraft());
      return;
    }

    await cubit.refreshSelectedLesson();

    if (!mounted) return;

    final LessonModel? refreshed = cubit.state.selectedLesson;

    if (refreshed == null) return;

    setState(() {
      _draft = refreshed.exam == null
          ? _draft.copyWith(clearExam: true)
          : _draft.copyWith(exam: refreshed.exam);
    });
    cubit.updateDraft(_currentDraft());
  }

  Future<void> _saveChanges(LessonsCubit cubit) async {
    cubit.updateDraft(_currentDraft());

    final bool wasCreating = cubit.state.isCreatingLesson;
    final bool published = _published;
    final LessonSaveOutcome outcome = await cubit.saveChanges(
      published: published,
    );

    if (!mounted) return;

    switch (outcome) {
      case LessonSaveOutcome.saved:
        showAppToast(
          context,
          message: wasCreating
              ? (published ? 'تم حفظ الحصة ونشرها' : 'تم حفظ الحصة')
              : 'تم حفظ التغييرات',
        );
        Navigator.of(context).pop();
      case LessonSaveOutcome.invalidName:
        await showLessonValidationDialog(context);
      case LessonSaveOutcome.invalidVideo:
        await showLessonYouTubeInvalidDialog(context);
      case LessonSaveOutcome.invalidExam:
        await showLessonExamValidationDialog(context);
      case LessonSaveOutcome.failure:
        await showLessonSaveErrorDialog(
          context,
          message: cubit.state.errorMessage,
        );
    }
  }

  Future<void> _deleteLesson(LessonsCubit cubit) async {
    final LessonModel? selected = cubit.state.selectedLesson;

    if (selected == null) return;

    final bool confirmed = await showLessonDeleteDialog(
      context,
      lessonTitle: selected.title,
    );

    if (!confirmed || !mounted) return;

    final bool deleted = await cubit.deleteSelectedLesson();

    if (!mounted) return;

    if (deleted) {
      showAppToast(context, message: 'تم حذف الحصة');
      Navigator.of(context).pop();
    } else {
      showAppToast(
        context,
        message: cubit.state.errorMessage ?? 'تعذّر حذف الحصة، حاول مرة أخرى',
        icon: Icons.error_outline_rounded,
      );
    }
  }
}
