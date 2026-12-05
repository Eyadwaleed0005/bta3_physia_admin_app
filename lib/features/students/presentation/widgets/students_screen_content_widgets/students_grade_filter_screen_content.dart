import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/students/presentation/cubit/students_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StudentsGradeFilterScreenContent extends StatelessWidget {
  final StudentsCubit cubit;

  const StudentsGradeFilterScreenContent({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final GradeEntity? currentGrade = cubit.state.gradeFilter;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          child: CustomScreenHeader(
            title: 'الطلاب',
            subtitle: 'إدارة الطلاب والتفعيلات',
            onBack: () => Navigator.of(context).pop(),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'اختر الصف الدراسي',
                  style: AppTextStyle.font20TextLightBoldTajawal(),
                ),
                verticalSpace(16),
                AppActionTile(
                  icon: Icons.school_outlined,
                  title: 'كل الصفوف',
                  subtitle: 'عرض جميع الطلاب',
                  isSelected: currentGrade == null,
                  onTap: () {
                    cubit.selectGrade(null);
                    Navigator.of(context).pop();
                  },
                ),
                verticalSpace(10),
                _GradesList(cubit: cubit, currentGrade: currentGrade),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GradesList extends StatelessWidget {
  const _GradesList({required this.cubit, required this.currentGrade});

  final StudentsCubit cubit;
  final GradeEntity? currentGrade;

  @override
  Widget build(BuildContext context) {
    final List<GradeEntity> grades = cubit.state.availableGrades;

    if (cubit.state.isGradesLoading && grades.isEmpty) {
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

    final String? error = cubit.state.gradesErrorMessage;

    if (grades.isEmpty && error != null) {
      return AppNoticeCard(
        title: 'تعذّر تحميل الصفوف',
        message: error,
        footer: CustomButton(
          text: 'إعادة المحاولة',
          onPressed: cubit.loadGrades,
          height: 48.h,
          background: ColorPalette.accent,
          foreground: ColorPalette.textPrimary,
          borderRadius: 24.r,
          textStyle: AppTextStyle.font14TextPrimaryBoldTajawal(),
        ),
      );
    }

    if (grades.isEmpty) {
      return const AppNoticeCard(
        title: 'لا توجد صفوف مفعّلة',
        message: 'فعّل صفًا من شاشة الصفوف الدراسية أولًا.',
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: grades.length,
      itemBuilder: (BuildContext context, int index) {
        final GradeEntity grade = grades[index];

        return AppActionTile(
          icon: Icons.school_outlined,
          title: grade.name,
          subtitle: 'عرض طلاب هذا الصف',
          isSelected: currentGrade?.gradeId == grade.gradeId,
          onTap: () {
            cubit.selectGrade(grade);
            Navigator.of(context).pop();
          },
        );
      },
      separatorBuilder: (BuildContext context, int index) => verticalSpace(10),
    );
  }
}
