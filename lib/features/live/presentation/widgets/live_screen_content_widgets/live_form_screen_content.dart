import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_text_form_field.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/live/domain/entities/meeting_type.dart';
import 'package:bta3_physia_admin/features/live/presentation/cubit/live_session_cubit.dart';
import 'package:bta3_physia_admin/features/live/presentation/widgets/live_dialogs/live_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LiveFormScreenContent extends StatefulWidget {
  const LiveFormScreenContent({super.key});

  @override
  State<LiveFormScreenContent> createState() => _LiveFormScreenContentState();
}

class _LiveFormScreenContentState extends State<LiveFormScreenContent> {
  static const double _bottomContentInset = 24;

  late final TextEditingController _titleController;
  late final TextEditingController _urlController;
  GradeEntity? _selectedGrade;
  MeetingType? _selectedPlatform;
  late final String _initialTitle;
  late final String _initialUrl;
  String? _initialGradeId;
  MeetingType? _initialPlatform;
  bool _isSaving = false;

  bool get _isChanged {
    return _titleController.text.trim() != _initialTitle ||
        _urlController.text.trim() != _initialUrl ||
        _selectedGrade?.gradeId != _initialGradeId ||
        _selectedPlatform != _initialPlatform;
  }

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController();
    _urlController = TextEditingController();

    _initialTitle = '';
    _initialUrl = '';
    _initialGradeId = null;
    _initialPlatform = null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isChanged,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;

        _handleBack();
      },
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            child: CustomScreenHeader(
              title: 'إنشاء البث',
              subtitle: 'إدارة المحتوى والبيانات',
              onBack: () => _handleBack(),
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomTextFormField(
                    controller: _titleController,
                    labelText: 'عنوان البث',
                    hintText: 'مثال: مراجعة الفصل الأول',
                    textInputAction: TextInputAction.next,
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
                  verticalSpace(12),
                  AppActionTile(
                    icon: Icons.school_outlined,
                    title: 'الصف الدراسي',
                    subtitle: _selectedGrade?.name ?? 'اختر الصف',
                    showBorder: true,
                    onTap: () => _openGradePicker(),
                  ),
                  verticalSpace(12),
                  AppActionTile(
                    icon: Icons.live_tv_rounded,
                    title: 'منصة البث',
                    subtitle: _selectedPlatform?.value ?? 'اختر المنصة',
                    showBorder: true,
                    onTap: () => _openProviderPicker(),
                  ),
                  verticalSpace(16),
                  CustomTextFormField(
                    controller: _urlController,
                    labelText: 'رابط البث',
                    hintText: 'https://...',
                    keyboardType: TextInputType.url,
                    textInputAction: TextInputAction.done,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.left,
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
                  AppInfoCard(
                    color: ColorPalette.panelGlass,
                    title: 'إنهاء البث يدويًا',
                    text:
                        'انتهاء الاجتماع على Zoom أو Google Meet لا يخفي '
                        'البث من التطبيق. أنهِ البث من هنا.',
                    titleStyle: AppTextStyle.font16TextSecondaryBoldTajawal(),
                  ),
                  verticalSpace(18),
                  CustomButton(
                    text: 'نشر البث',
                    onPressed: () => _handleSave(),
                    isLoading: _isSaving,
                    height: 52.h,
                    background: ColorPalette.accent,
                    foreground: ColorPalette.textPrimary,
                    borderRadius: 24.r,
                    textStyle: AppTextStyle.font15TextPrimaryBoldTajawal(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleBack() async {
    if (!_isChanged) {
      Navigator.of(context).pop();
      return;
    }

    final LiveLeaveAction? action = await showLiveLeaveDialog(context);

    if (!mounted || action == null) return;

    switch (action) {
      case LiveLeaveAction.save:
        await _handleSave();
      case LiveLeaveAction.discard:
        Navigator.of(context).pop();
    }
  }

  Future<void> _handleSave() async {
    final String title = _titleController.text.trim();
    final String url = _urlController.text.trim();
    final GradeEntity? grade = _selectedGrade;
    final MeetingType? platform = _selectedPlatform;

    if (title.isEmpty || grade == null || platform == null) {
      await showLiveInvalidDialog(context);
      return;
    }

    if (!_isValidUrl(url, platform)) {
      await showLiveInvalidDialog(context);
      return;
    }

    final LiveSessionCubit cubit = context.read<LiveSessionCubit>();

    if (cubit.state.hasLiveForGrade(grade.gradeId)) {
      final bool? viewCurrent = await showLiveBusyDialog(
        context,
        gradeName: grade.name,
      );

      if (!mounted) return;
      if (viewCurrent == true) {
        Navigator.of(context).pop();
      }
      return;
    }

    setState(() => _isSaving = true);

    final bool saved = await cubit.saveLiveSession(
      title: title,
      gradeId: grade.gradeId,
      meetingType: platform,
      meetingUrl: url,
    );

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (!saved) {
      showAppToast(
        context,
        message:
            cubit.state.errorModel?.message ?? 'تعذّر حفظ البث. حاول مرة أخرى.',
      );
      return;
    }

    showAppToast(context, message: 'تم نشر البث');
    Navigator.of(context).pop();
  }

  Future<void> _openGradePicker() async {
    final LiveSessionCubit cubit = context.read<LiveSessionCubit>();

    if (cubit.state.grades.isEmpty && !cubit.state.isGradesLoading) {
      await cubit.loadGrades();
    }

    if (!mounted) return;

    final GradeEntity? grade = await showLiveGradeDialog(context);

    if (grade != null && mounted) {
      setState(() => _selectedGrade = grade);
    }
  }

  Future<void> _openProviderPicker() async {
    final MeetingType? platform = await showLiveProviderDialog(context);

    if (platform != null && mounted) {
      setState(() => _selectedPlatform = platform);
    }
  }

  bool _isValidUrl(String value, MeetingType platform) {
    return platform.matchesUrl(value);
  }
}
