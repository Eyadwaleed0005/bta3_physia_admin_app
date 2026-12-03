import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_text_form_field.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_draft.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/data/models/dummy_courses_data.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_data/course_cover_picker.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_dialogs/course_dialogs.dart';
import 'package:bta3_physia_admin/features/grades/data/models/grade_model.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/args/lesson_args.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseDataScreenContent extends StatefulWidget {
  const CourseDataScreenContent({super.key});

  @override
  State<CourseDataScreenContent> createState() =>
      _CourseDataScreenContentState();
}

class _CourseDataScreenContentState extends State<CourseDataScreenContent> {
  static const double _bottomContentInset = 24;

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late CourseDraft _draft;
  late final bool _isCreated;
  String? _draftCourseId;

  @override
  void initState() {
    super.initState();

    final CourseDetailsState state = context.read<CourseDetailsCubit>().state;

    _isCreated = state.isCreatingCourse;
    _draft = state.draft ?? CourseDraft.empty();
    _nameController = TextEditingController(text: _draft.title);
    _descriptionController = TextEditingController(text: _draft.description);
  }

  @override
  void dispose() {
    if (_isCreated && _draftCourseId != null) {
      DummyCoursesData.deleteDraftCourse(_draftCourseId!);
    }

    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _isCreated,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;

        _closeWithDraft();
      },
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            child: CustomScreenHeader(
              title: 'بيانات الكورس',
              subtitle: 'الاسم، الصورة والوصف',
              onBack: _handleBack,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                20.w,
                8.h,
                20.w,
                _bottomContentInset.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'البيانات الأساسية',
                    textAlign: TextAlign.center,
                    style: AppTextStyle.font20TextLightBoldTajawal(),
                  ),
                  verticalSpace(16),
                  CourseCoverPicker(
                    coverAsset: _draft.coverAsset,
                    onTap: _pickCover,
                  ),
                  verticalSpace(18),
                  CustomTextFormField(
                    controller: _nameController,
                    hintText: 'اكتب اسم الكورس',
                    labelText: 'اسم الكورس',
                    isRequired: true,
                    suffixIcon: Icon(
                      Icons.edit_outlined,
                      size: 20.r,
                      color: ColorPalette.teal200,
                    ),
                    onSuffixTap: _editName,
                    fillColor: ColorPalette.fieldFill,
                    borderColor: ColorPalette.fieldBorder,
                    focusedBorderColor: ColorPalette.teal200,
                    textStyle: AppTextStyle.font14CreamRegularTajawal(),
                    hintStyle: AppTextStyle.font13TextMutedRegularTajawal(),
                    labelStyle: AppTextStyle.font13TextLightSemiBoldTajawal(),
                    cursorColor: ColorPalette.accent,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 16.h,
                    ),
                  ),
                  verticalSpace(14),
                  CustomTextFormField(
                    controller: _descriptionController,
                    hintText: 'اكتب وصف الكورس',
                    labelText: 'وصف الكورس',
                    maxLines: 3,
                    fillColor: ColorPalette.fieldFill,
                    borderColor: ColorPalette.fieldBorder,
                    focusedBorderColor: ColorPalette.teal200,
                    textStyle: AppTextStyle.font14CreamRegularTajawal(),
                    hintStyle: AppTextStyle.font13TextMutedRegularTajawal(),
                    labelStyle: AppTextStyle.font13TextLightSemiBoldTajawal(),
                    cursorColor: ColorPalette.accent,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 16.h,
                    ),
                  ),
                  verticalSpace(16),

                  verticalSpace(10),
                  if (_isCreated) ...[
                    AppActionTile(
                      title: 'حصص الكورس',
                      subtitle: _draftLessonsLabel(),
                      icon: Icons.menu_book_outlined,
                      onTap: _openDraftLessons,
                    ),
                    verticalSpace(10),
                    AppActionTile(
                      title: 'الصف الدراسي',
                      subtitle: _draft.gradeLabel,
                      icon: Icons.school_outlined,
                      onTap: _pickGrade,
                    ),
                    verticalSpace(10),
                    AppActionTile(
                      title: 'نوع الإتاحة',
                      subtitle: _draft.accessLabel,
                      icon: Icons.lock_outline_rounded,
                      onTap: _pickAccess,
                    ),
                    verticalSpace(20),
                  ] else
                    verticalSpace(10),
                  CustomButton(
                    text: _isCreated ? 'إضافة الكورس' : 'حفظ البيانات',
                    onPressed: _submit,
                    isLoading: context
                        .watch<CourseDetailsCubit>()
                        .state
                        .isSaving,
                    height: 52.h,
                    background: ColorPalette.accent,
                    foreground: ColorPalette.textPrimary,
                    borderRadius: 24.r,
                    textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  CourseDraft _currentDraft() {
    return _draft.copyWith(
      title: _nameController.text,
      description: _descriptionController.text,
    );
  }

  String _draftLessonsLabel() {
    if (_draftCourseId == null) {
      return 'إضافة الفيديوهات وPDF وتدريبات الحصص';
    }

    final int count = DummyCoursesData.draftLessonsOf(_draftCourseId!).length;

    if (count == 0) {
      return 'لم تُضف حصص بعد · إضافة الفيديوهات والتدريبات';
    }

    return '${LessonModel.countLabel(count)} · '
        'الفيديوهات والمذكرات والتدريبات';
  }

  Future<void> _openDraftLessons() async {
    final CourseDraft draft = _currentDraft();
    final String draftCourseId = _draftCourseId ??=
        DummyCoursesData.newDraftCourseId();

    DummyCoursesData.upsertDraftCourse(id: draftCourseId, draft: draft);

    await Navigator.of(context).pushNamed(
      RouteNames.lessonsScreen,
      arguments: LessonsScreenArgs(
        courseId: draftCourseId,
        courseTitle: draft.title,
      ),
    );

    if (!mounted) return;

    setState(() {});
  }

  void _handleBack() {
    if (_isCreated) {
      Navigator.of(context).pop();
      return;
    }

    _closeWithDraft();
  }

  void _closeWithDraft() {
    context.read<CourseDetailsCubit>().updateDraft(_currentDraft());
    Navigator.of(context).pop();
  }

  Future<void> _pickCover() async {
    final String? cover = await showCourseCoverPickerDialog(context);

    if (cover == null || !mounted) return;

    setState(() {
      _draft = _draft.copyWith(coverAsset: cover);
    });
  }

  Future<void> _editName() async {
    final String? name = await showCourseNameEditDialog(
      context,
      initialName: _nameController.text,
    );

    if (name == null || !mounted) return;

    _nameController.text = name;
    setState(() {
      _draft = _draft.copyWith(title: name);
    });
  }

  Future<void> _pickGrade() async {
    final GradeModel? grade = await showCourseGradePicker(
      context,
      selectedGradeId: _draft.gradeId,
    );

    if (grade == null || !mounted) return;

    setState(() {
      _draft = _draft.copyWith(gradeId: grade.id);
    });
  }

  Future<void> _pickAccess() async {
    final CourseAccess? access = await showCourseAccessPicker(
      context,
      current: _draft.access,
      confirmSwitch: !_isCreated,
    );

    if (access == null || !mounted) return;

    setState(() {
      _draft = _draft.copyWith(access: access);
    });
  }

  Future<void> _submit() async {
    final CourseDraft draft = _currentDraft();

    if (!draft.isValid) {
      showAppToast(
        context,
        message: 'أكمل اسم الكورس واختر الصف الدراسي أولاً',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    final CourseDetailsCubit cubit = context.read<CourseDetailsCubit>();

    if (!_isCreated) {
      cubit.updateDraft(draft);
      Navigator.of(context).pop();
      return;
    }

    final bool created = await cubit.createCourse(
      draft,
      draftLessonsCourseId: _draftCourseId,
    );

    if (!mounted) return;

    if (created) {
      showAppToast(context, message: 'تمت إضافة الكورس');
      Navigator.of(context).pop(true);
    } else {
      showAppToast(
        context,
        message: cubit.state.courseErrorMessage ?? 'تعذّرت إضافة الكورس',
        icon: Icons.error_outline_rounded,
      );
    }
  }
}
