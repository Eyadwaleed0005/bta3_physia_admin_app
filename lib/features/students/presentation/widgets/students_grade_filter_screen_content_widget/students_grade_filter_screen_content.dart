import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_action_tile.dart';

import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/students/presentation/cubit/students_cubit.dart';
import 'package:bta3_physia_admin/features/students/presentation/cubit/students_state.dart';
import 'package:bta3_physia_admin/features/students/presentation/widgets/students_grade_filter_screen_content_widget/grade_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StudentsGradeFilterScreenContent extends StatelessWidget {
  final StudentsCubit cubit;

  const StudentsGradeFilterScreenContent({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudentsCubit, StudentsState>(
      bloc: cubit,
      builder: (BuildContext context, StudentsState state) {
        final GradeEntity? currentGrade = state.gradeFilter;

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
                    GradesBody(
                      cubit: cubit,
                      state: state,
                      currentGrade: currentGrade,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
