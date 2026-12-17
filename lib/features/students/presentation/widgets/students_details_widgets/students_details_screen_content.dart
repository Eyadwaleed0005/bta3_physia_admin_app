import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/core/widgets/app_shimmer.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/students/presentation/cubit/student_details_cubit.dart';
import 'package:bta3_physia_admin/features/students/presentation/cubit/student_details_state.dart';
import 'package:bta3_physia_admin/features/students/presentation/widgets/students_details_widgets/students_details_body.dart';
import 'package:bta3_physia_admin/features/students/presentation/widgets/students_states/students_failure_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StudentsDetailsScreenContent extends StatelessWidget {
  const StudentsDetailsScreenContent({super.key});

  static const double _bottomContentInset = 24;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudentDetailsCubit, StudentDetailsState>(
      buildWhen: (StudentDetailsState previous, StudentDetailsState current) {
        return previous.status != current.status ||
            previous.student != current.student ||
            previous.availableGrades != current.availableGrades ||
            previous.errorMessage != current.errorMessage;
      },
      builder: (BuildContext context, StudentDetailsState state) {
        final StudentDetailsCubit cubit = context.read<StudentDetailsCubit>();

        return PopScope(
          canPop: !state.isLoading,
          child: AbsorbPointer(
            absorbing: state.isLoading,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 12.h,
                  ),
                  child: CustomScreenHeader(
                    title: 'إعدادات الطلاب',
                    subtitle: 'بيانات الحساب والصلاحيات',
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
                    child: _buildBody(state: state, cubit: cubit),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

Widget _buildBody({
  required StudentDetailsState state,
  required StudentDetailsCubit cubit,
}) {
  switch (state.status) {
    case StudentDetailsStatus.loading:
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Center(
            child: AppLoadingIndicator(
              color: ColorPalette.teal200,
              size: 18,
              title: 'جارٍ تحميل بيانات الطالب...',
            ),
          ),
          verticalSpace(24),
          AppShimmer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppSkeletonBox(height: 114, radius: 24),
                verticalSpace(16),
                const AppSkeletonBox(height: 50),
                verticalSpace(16),
                const AppSkeletonBox(height: 60),
                verticalSpace(10),
                const AppSkeletonBox(height: 50),
                verticalSpace(10),
                const AppSkeletonBox(height: 60),
                verticalSpace(10),
                const AppSkeletonBox(height: 60),
              ],
            ),
          ),
        ],
      );

    case StudentDetailsStatus.failure:
      return StudentsFailureState(
        title: 'تعذّر تحميل بيانات الطالب',
        message:
            state.errorMessage ?? 'تأكد من الاتصال بالإنترنت وأعد المحاولة.',
        onRetry: cubit.retry,
      );

    case StudentDetailsStatus.success:
      final student = state.student;

      if (student == null) {
        return StudentsFailureState(
          title: 'تعذّر تحميل بيانات الطالب',
          message: 'ارجع إلى القائمة واختر الطالب مرة أخرى.',
          onRetry: cubit.retry,
        );
      }

      return StudentsDetailsBody(student: student);
  }
}
