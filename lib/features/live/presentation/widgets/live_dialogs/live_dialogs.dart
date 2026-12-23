import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_dialog.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/live/domain/entities/meeting_type.dart';
import 'package:bta3_physia_admin/features/live/presentation/cubit/live_session_cubit.dart';
import 'package:bta3_physia_admin/features/live/presentation/cubit/live_session_state.dart';
import 'package:bta3_physia_admin/features/live/presentation/widgets/live_screen_content_widgets/live_selection_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum LiveLeaveAction { save, discard }

const Color _barrierColor = Color(0x8C000000);

AppInfoCard _dialogNotice({required String title, required String message}) {
  return AppInfoCard(
    title: title,
    text: message,
    titleStyle: AppTextStyle.font16TextSecondaryBoldTajawal(),
  );
}

Future<bool?> showLiveEndDialog(BuildContext context) {
  return CustomDialog.showConfirm(
    context,
    title: 'إنهاء البث الحالي؟',
    subtitle: 'راجع البيانات قبل المتابعة',
    primaryText: 'تأكيد إنهاء البث',
    secondaryText: 'الاحتفاظ بالبث',
    body: _dialogNotice(
      title: 'إنهاء البث داخل التطبيق',
      message:
          'لن ينهي هذا الإجراء الاجتماع في Zoom أو Google Meet. ينهي هذا '
          'الإجراء بث هذا الصف فقط، وتبقى بثوث الصفوف الأخرى كما هي.',
    ),
  );
}

Future<bool?> showLiveBusyDialog(
  BuildContext context, {
  required String gradeName,
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: _barrierColor,
    builder: (BuildContext dialogContext) {
      return CustomDialog(
        title: 'يوجد بث حالي لهذا الصف',
        subtitle: 'يمكنك إعادة المحاولة',
        primaryButtonText: 'عرض البث الحالي',
        showSecondaryButton: false,
        maxHeightFactor: 0.9,
        body: _dialogNotice(
          title: 'أنهِ بث هذا الصف أولًا',
          message:
              'يمكن تشغيل بث واحد لكل صف. أنهِ بث "$gradeName" قبل نشر '
              'بث جديد له.',
        ),
        onPrimaryPressed: () => Navigator.of(dialogContext).pop(true),
      );
    },
  );
}

Future<void> showLiveInvalidDialog(BuildContext context) {
  return CustomDialog.showNotice(
    context,
    title: 'راجع عنوان البث والرابط',
    subtitle: 'يمكنك إعادة المحاولة',
    buttonText: 'تعديل بيانات البث',
    body: _dialogNotice(
      title: 'عنوان ورابط صحيحان مطلوبان',
      message:
          'أدخل عنوانًا ورابطًا كاملًا يبدأ بـ https:// للمنصة المختارة. '
          'يجب أن يكون رابط Zoom أو Google Meet صحيحًا ومباشرًا.',
    ),
  );
}

Future<LiveLeaveAction?> showLiveLeaveDialog(BuildContext context) {
  return showDialog<LiveLeaveAction>(
    context: context,
    barrierColor: _barrierColor,
    builder: (BuildContext dialogContext) {
      return CustomDialog(
        title: 'تغييرات البث غير محفوظة',
        subtitle: 'راجع البيانات قبل المتابعة',
        primaryButtonText: 'حفظ بيانات البث',
        secondaryButtonText: 'تجاهل التغييرات',
        tertiaryButtonText: 'متابعة التحرير',
        maxHeightFactor: 0.9,
        body: _dialogNotice(
          title: 'البث الحالي يحتفظ ببياناته',
          message: 'يمكنك حفظ التعديلات أو تجاهلها أو متابعة التحرير.',
        ),
        onPrimaryPressed: () =>
            Navigator.of(dialogContext).pop(LiveLeaveAction.save),
        onSecondaryPressed: () =>
            Navigator.of(dialogContext).pop(LiveLeaveAction.discard),
        onTertiaryPressed: () => Navigator.of(dialogContext).pop(),
      );
    },
  );
}

Future<GradeEntity?> showLiveGradeDialog(BuildContext context) {
  final LiveSessionCubit cubit = context.read<LiveSessionCubit>();

  return showDialog<GradeEntity>(
    context: context,
    barrierColor: _barrierColor,
    builder: (BuildContext dialogContext) {
      return CustomDialog(
        title: 'صف البث',
        subtitle: 'راجع البيانات قبل المتابعة',
        showPrimaryButton: false,
        showSecondaryButton: false,
        maxHeightFactor: 0.9,
        body: BlocBuilder<LiveSessionCubit, LiveSessionState>(
          bloc: cubit,
          builder: (BuildContext context, LiveSessionState state) {
            return _LiveGradePickerBody(
              state: state,
              onRetry: cubit.loadGrades,
              onSelect: (GradeEntity grade) =>
                  Navigator.of(dialogContext).pop(grade),
            );
          },
        ),
      );
    },
  );
}

class _LiveGradePickerBody extends StatelessWidget {
  const _LiveGradePickerBody({
    required this.state,
    required this.onRetry,
    required this.onSelect,
  });

  final LiveSessionState state;
  final VoidCallback onRetry;
  final ValueChanged<GradeEntity> onSelect;

  @override
  Widget build(BuildContext context) {
    if (state.isGradesLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: AppLoadingIndicator(
            color: ColorPalette.teal200,
            size: 18,
            title: 'جارٍ تحميل الصفوف...',
          ),
        ),
      );
    }

    if (state.grades.isEmpty) {
      final String? error = state.gradesErrorMessage;

      return AppNoticeCard(
        title: error == null ? 'لا توجد صفوف مفعّلة' : 'تعذّر تحميل الصفوف',
        message: error ?? 'فعّل صفًا من شاشة الصفوف الدراسية قبل إنشاء بث.',
        footer: error == null
            ? null
            : CustomButton(
                text: 'إعادة المحاولة',
                onPressed: onRetry,
                height: 48.h,
                background: ColorPalette.accent,
                foreground: ColorPalette.textPrimary,
                borderRadius: 24.r,
                textStyle: AppTextStyle.font14TextPrimaryBoldTajawal(),
              ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: state.grades.length,
      itemBuilder: (BuildContext context, int index) {
        final GradeEntity grade = state.grades[index];
        final bool hasLive = state.hasLiveForGrade(grade.gradeId);

        return LiveSelectionRow(
          icon: hasLive ? Icons.live_tv_rounded : Icons.school_outlined,
          title: grade.name,
          subtitle: hasLive ? 'يوجد بث حالي لهذا الصف' : 'اختيار الصف',
          onTap: () => onSelect(grade),
        );
      },
      separatorBuilder: (BuildContext context, int index) => verticalSpace(6),
    );
  }
}

Future<MeetingType?> showLiveProviderDialog(BuildContext context) {
  return showDialog<MeetingType>(
    context: context,
    barrierColor: _barrierColor,
    builder: (BuildContext dialogContext) {
      return CustomDialog(
        title: 'منصة البث',
        subtitle: 'راجع البيانات قبل المتابعة',
        showPrimaryButton: false,
        showSecondaryButton: false,
        maxHeightFactor: 0.9,
        body: ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: MeetingType.values.length,
          itemBuilder: (BuildContext context, int index) {
            final MeetingType platform = MeetingType.values[index];

            return LiveSelectionRow(
              icon: Icons.person_outline_rounded,
              title: platform.value,
              subtitle: 'يفتح خارج التطبيق',
              onTap: () => Navigator.of(dialogContext).pop(platform),
            );
          },
          separatorBuilder: (BuildContext context, int index) =>
              verticalSpace(6),
        ),
      );
    },
  );
}
