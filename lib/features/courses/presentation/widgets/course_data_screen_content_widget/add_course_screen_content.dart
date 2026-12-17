import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_text_form_field.dart';
import 'package:bta3_physia_admin/features/courses/domain/entities/course_image_file.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/add_course_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/add_course_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_data_screen_content_widget/course_cover_picker.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_dialogs/course_dialogs.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddCourseScreenContent extends StatefulWidget {
  const AddCourseScreenContent({super.key});

  @override
  State<AddCourseScreenContent> createState() => _AddCourseScreenContentState();
}

class _AddCourseScreenContentState extends State<AddCourseScreenContent> {
  static const double _bottomContentInset = 24;

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();

    final AddCourseState state = context.read<AddCourseCubit>().state;

    _nameController = TextEditingController(text: state.name);
    _descriptionController = TextEditingController(text: state.description);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddCourseCubit, AddCourseState>(
      builder: (BuildContext context, AddCourseState state) {
        final AddCourseCubit cubit = context.read<AddCourseCubit>();

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: CustomScreenHeader(
                title: 'إضافة كورس',
                subtitle: 'الاسم، الصورة والوصف',
                onBack: () => Navigator.of(context).pop(),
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
                child: _buildBody(context, cubit, state),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    AddCourseCubit cubit,
    AddCourseState state,
  ) {
    if (state.hasPageFailure) {
      return AppNoticeCard(
        title: 'تعذّر تحميل بيانات الإضافة',
        message: state.pageError?.message ?? 'يمكنك إعادة المحاولة.',
        footer: CustomButton(
          text: 'إعادة المحاولة',
          onPressed: cubit.retry,
          height: 48.h,
          background: ColorPalette.accent,
          foreground: ColorPalette.textPrimary,
          borderRadius: 24.r,
          textStyle: AppTextStyle.font14TextPrimaryBoldTajawal(),
        ),
      );
    }

    if (!state.isPageReady) {
      return const Center(
        child: AppLoadingIndicator(
          color: ColorPalette.teal200,
          size: 18,
          title: 'جارٍ تحضير بيانات الإضافة',
        ),
      );
    }

    return Column(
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
          coverSource: state.imagePreviewSource,
          onTap: () => _pickCover(cubit),
        ),
        if (state.imagePreviewSource.trim().isNotEmpty) ...[
          verticalSpace(10),
          CustomSecondaryButton(
            text: 'إزالة الغلاف',
            onPressed: cubit.removeCover,
            height: 46.h,
            backgroundColor: ColorPalette.panelGlass,
            borderColor: ColorPalette.fieldBorder,
            borderWidth: 1,
            borderRadius: 20.r,
            foregroundColor: ColorPalette.textLight,
            textStyle: AppTextStyle.font14TextLightBoldTajawal(),
          ),
        ],
        verticalSpace(18),
        CustomTextFormField(
          controller: _nameController,
          hintText: 'اكتب اسم الكورس',
          labelText: 'اسم الكورس',
          isRequired: true,
          onChanged: cubit.changeName,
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
          isRequired: true,
          maxLines: 3,
          onChanged: cubit.changeDescription,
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
        AppActionTile(
          title: 'الصف الدراسي',
          subtitle: state.gradeLabel,
          icon: Icons.school_outlined,
          onTap: () => _pickGrade(context, cubit, state),
        ),
        verticalSpace(10),
        AppActionTile(
          title: 'نوع الإتاحة',
          subtitle: state.isFree ? 'مجاني' : 'مدفوع',
          icon: Icons.lock_outline_rounded,
          onTap: () => _pickAccess(context, cubit, state),
        ),
        verticalSpace(10),
        AppActionTile(
          title: 'حالة النشر',
          subtitle: state.isPublished ? 'منشور' : 'غير منشور',
          icon: Icons.publish_outlined,
          isSelected: state.isPublished,
          onTap: () => cubit.setPublished(!state.isPublished),
        ),
        verticalSpace(20),
        CustomButton(
          text: 'إضافة الكورس',
          onPressed: () => _submit(context, cubit),
          isLoading: state.isSaving,
          height: 52.h,
          background: ColorPalette.accent,
          foreground: ColorPalette.textPrimary,
          borderRadius: 24.r,
          textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
        ),
      ],
    );
  }

  Future<void> _pickCover(AddCourseCubit cubit) async {
    final CourseImageFile? cover = await showCourseCoverPickerDialog(context);

    if (cover == null || !mounted) return;

    cubit.selectCover(cover);
  }

  Future<void> _pickGrade(
    BuildContext context,
    AddCourseCubit cubit,
    AddCourseState state,
  ) async {
    final GradeEntity? grade = await showCourseGradePicker(
      context,
      grades: state.grades,
      selectedGradeId: state.gradeId,
    );

    if (grade == null || !context.mounted) return;

    cubit.selectGrade(grade.gradeId);
  }

  Future<void> _pickAccess(
    BuildContext context,
    AddCourseCubit cubit,
    AddCourseState state,
  ) async {
    final bool? isFree = await showCourseAccessPicker(
      context,
      isFree: state.isFree,
    );

    if (isFree == null || !context.mounted) return;

    cubit.setFree(isFree);
  }

  Future<void> _submit(BuildContext context, AddCourseCubit cubit) async {
    if (!cubit.state.isValid) {
      showAppToast(
        context,
        message: 'أكمل اسم الكورس ووصفه واختر الصف الدراسي أولاً',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    final bool created = await cubit.createCourse();

    if (!context.mounted) return;

    if (created) {
      showAppToast(context, message: 'تمت إضافة الكورس');
      Navigator.of(context).pop(true);
    } else {
      showAppToast(
        context,
        message: cubit.state.submissionError?.message ?? 'تعذّرت إضافة الكورس',
        icon: Icons.error_outline_rounded,
      );
    }
  }
}
