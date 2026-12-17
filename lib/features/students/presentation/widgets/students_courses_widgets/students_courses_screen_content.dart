import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/core/widgets/app_shimmer.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/students/presentation/cubit/student_courses_cubit.dart';
import 'package:bta3_physia_admin/features/students/presentation/cubit/student_courses_state.dart';
import 'package:bta3_physia_admin/features/students/presentation/widgets/students_courses_widgets/students_courses_body.dart';
import 'package:bta3_physia_admin/features/students/presentation/widgets/students_states/students_failure_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StudentsCoursesScreenContent extends StatelessWidget {
  const StudentsCoursesScreenContent({super.key});

  static const double _bottomContentInset = 24;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudentCoursesCubit, StudentCoursesState>(
      buildWhen: (StudentCoursesState previous, StudentCoursesState current) {
        return previous.status != current.status ||
            previous.courses != current.courses ||
            previous.student != current.student ||
            previous.gradeName != current.gradeName ||
            previous.isUpdatingCourse != current.isUpdatingCourse ||
            previous.updatingCourseId != current.updatingCourseId ||
            previous.errorMessage != current.errorMessage;
      },
      builder: (BuildContext context, StudentCoursesState state) {
        final StudentCoursesCubit cubit = context.read<StudentCoursesCubit>();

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
                    title: 'الكورسات والتفعيلات',
                    subtitle: 'إدارة الطلاب والتفعيلات',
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
  required StudentCoursesState state,
  required StudentCoursesCubit cubit,
}) {
  switch (state.status) {
    case StudentCoursesStatus.loading:
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Center(
            child: AppLoadingIndicator(
              color: ColorPalette.teal200,
              size: 18,
              title: 'جارٍ تحميل كورسات الطالب...',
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
                const AppSkeletonBox(height: 132),
                verticalSpace(12),
                const AppSkeletonBox(height: 132),
              ],
            ),
          ),
        ],
      );

    case StudentCoursesStatus.failure:
      return StudentsFailureState(
        title: 'تعذّر تحميل كورسات الطالب',
        message:
            state.errorMessage ?? 'تأكد من الاتصال بالإنترنت وأعد المحاولة.',
        onRetry: cubit.retry,
      );

    case StudentCoursesStatus.success:
      if (state.student == null) {
        return StudentsFailureState(
          title: 'تعذّر تحميل كورسات الطالب',
          message: 'ارجع إلى الإعدادات واختر الطالب مرة أخرى.',
          onRetry: cubit.retry,
        );
      }

      return StudentsCoursesBody(state: state);
  }
}
