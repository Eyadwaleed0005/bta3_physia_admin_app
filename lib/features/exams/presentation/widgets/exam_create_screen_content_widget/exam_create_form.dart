import 'package:bta3_physia_admin/core/helper/grade_name_helpers.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_text_form_field.dart';
import 'package:bta3_physia_admin/features/exams/presentation/widgets/exam_dialogs/exam_dialogs.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamCreateForm extends StatefulWidget {
  const ExamCreateForm({
    super.key,
    required this.grades,
    required this.isEditing,
    required this.initialExamName,
    required this.initialGradeId,
    required this.initialDurationMinutes,
    required this.initialIsPublished,
    required this.isBusy,
    required this.onSave,
  });

  final List<GradeEntity> grades;
  final bool isEditing;

  final String initialExamName;
  final String initialGradeId;
  final int initialDurationMinutes;
  final bool initialIsPublished;

  final bool isBusy;

  final Future<void> Function(
    String examName,
    String gradeId,
    int durationMinutes,
    bool isPublished,
    bool goToQuestions,
  )
  onSave;

  @override
  State<ExamCreateForm> createState() => _ExamCreateFormState();
}

class _ExamCreateFormState extends State<ExamCreateForm> {
  late final TextEditingController _titleController;
  late final TextEditingController _durationController;
  late String _gradeId;
  late bool _isPublished;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.initialExamName);
    _durationController = TextEditingController(
      text: widget.initialDurationMinutes == 0
          ? ''
          : widget.initialDurationMinutes.toString(),
    );
    _gradeId = widget.initialGradeId;
    _isPublished = widget.initialIsPublished;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;

        _handleBack();
      },
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            child: CustomScreenHeader(
              title: widget.isEditing ? 'تعديل الامتحان' : 'إنشاء امتحان',
              subtitle: 'بيانات الامتحان وأسئلته',
              onBack: _handleBack,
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
                  CustomTextFormField(
                    controller: _titleController,
                    hintText: 'اكتب اسم الامتحان',
                    labelText: 'اسم الامتحان',
                    isRequired: true,
                    enabled: !widget.isBusy,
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
                  AppActionTile(
                    icon: Icons.school_outlined,
                    title: 'الصف الدراسي',
                    subtitle: gradeNameOf(widget.grades, _gradeId),
                    onTap: widget.isBusy ? () {} : _pickGrade,
                  ),
                  verticalSpace(14),
                  CustomTextFormField(
                    controller: _durationController,
                    hintText: '٣٠',
                    labelText: 'مدة الامتحان بالدقائق',
                    keyboardType: TextInputType.number,
                    enabled: !widget.isBusy,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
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
                  if (!widget.isEditing) ...[
                    verticalSpace(14),
                    AppActionTile(
                      icon: _isPublished
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      title: 'حالة النشر',
                      subtitle: _isPublished ? 'منشور للطلاب' : 'غير منشور',
                      isSelected: _isPublished,
                      onTap: widget.isBusy
                          ? () {}
                          : () {
                              setState(() {
                                _isPublished = !_isPublished;
                              });
                            },
                    ),
                  ],
                  verticalSpace(16),
                  CustomButton(
                    text: 'التالي: إضافة الأسئلة',
                    onPressed: widget.isBusy
                        ? null
                        : () => _save(goToQuestions: true),
                    height: 52.h,
                    background: ColorPalette.accent,
                    foreground: ColorPalette.textPrimary,
                    borderRadius: 24.r,
                    textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
                  ),
                  if (widget.isEditing) ...[
                    verticalSpace(16),
                    CustomButton(
                      text: 'حفظ التغييرات',
                      onPressed: widget.isBusy
                          ? null
                          : () => _save(goToQuestions: false),
                      height: 52.h,
                      background: ColorPalette.fieldFill,
                      foreground: widget.isBusy
                          ? ColorPalette.textPrimary
                          : ColorPalette.textLight,
                      borderColor: widget.isBusy ? null : ColorPalette.border,
                      borderRadius: 24.r,
                      textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool get _hasChanges {
    return _titleController.text.trim() != widget.initialExamName.trim() ||
        _gradeId != widget.initialGradeId ||
        _durationMinutes != widget.initialDurationMinutes ||
        _isPublished != widget.initialIsPublished;
  }

  int get _durationMinutes {
    return int.tryParse(_durationController.text.trim()) ?? 0;
  }

  bool get _isValid {
    return _titleController.text.trim().isNotEmpty &&
        _gradeId.trim().isNotEmpty &&
        _durationMinutes > 0 &&
        widget.grades.any((GradeEntity grade) {
          return grade.gradeId == _gradeId;
        });
  }

  Future<void> _handleBack() async {
    if (widget.isBusy) return;

    if (!_hasChanges) {
      Navigator.of(context).pop();
      return;
    }

    final ExamUnsavedAction? action = await showExamUnsavedChangesDialog(
      context,
    );

    if (!mounted || action == null) return;

    switch (action) {
      case ExamUnsavedAction.save:
        await _save(goToQuestions: false);
      case ExamUnsavedAction.discard:
        Navigator.of(context).pop();
      case ExamUnsavedAction.resume:
        break;
    }
  }

  Future<void> _pickGrade() async {
    final String? gradeId = await showExamGradeDialog(
      context,
      grades: widget.grades,
      selectedGradeId: _gradeId,
    );

    if (!mounted || gradeId == null || gradeId.isEmpty) return;

    setState(() {
      _gradeId = gradeId;
    });
  }

  Future<void> _save({required bool goToQuestions}) async {
    if (!_isValid) {
      await showExamValidationDialog(context);
      return;
    }

    await widget.onSave(
      _titleController.text,
      _gradeId,
      _durationMinutes,
      _isPublished,
      goToQuestions,
    );
  }
}
