import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_shimmer.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/students/domain/entities/student_entity.dart';
import 'package:bta3_physia_admin/features/students/presentation/cubit/student_results_cubit.dart';
import 'package:bta3_physia_admin/features/students/presentation/cubit/student_results_state.dart';
import 'package:bta3_physia_admin/features/students/presentation/widgets/students_details_widgets/student_profile_card.dart';
import 'package:bta3_physia_admin/features/students/presentation/widgets/students_results_widgets/student_result_card.dart';
import 'package:bta3_physia_admin/features/students/presentation/widgets/students_states/students_failure_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StudentsResultsScreenContent extends StatelessWidget {
  const StudentsResultsScreenContent({super.key});

  static const double _bottomContentInset = 24;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudentResultsCubit, StudentResultsState>(
      buildWhen: (StudentResultsState previous, StudentResultsState current) {
        return previous.status != current.status ||
            previous.results != current.results ||
            previous.student != current.student ||
            previous.errorMessage != current.errorMessage;
      },
      builder: (BuildContext context, StudentResultsState state) {
        final StudentResultsCubit cubit = context.read<StudentResultsCubit>();

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: CustomScreenHeader(
                title: 'سجل النتائج',
                subtitle: 'نتائج امتحانات الصف الحالي',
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
        );
      },
    );
  }
}

Widget _buildBody ({
  required StudentResultsState state,
  required StudentResultsCubit cubit,
})  {

    switch (state.status) {
      case StudentResultsStatus.loading:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Center(
              child: AppLoadingIndicator(
                color: ColorPalette.teal200,
                size: 18,
                title: 'جارٍ تحميل النتائج...',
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
                  const AppSkeletonBox(height: 76),
                  verticalSpace(12),
                  const AppSkeletonBox(height: 76),
                ],
              ),
            ),
          ],
        );

      case StudentResultsStatus.failure:
        return StudentsFailureState(
          title: 'تعذّر تحميل نتائج الطالب',
          message:
              state.errorMessage ?? 'تأكد من الاتصال بالإنترنت وأعد المحاولة.',
          onRetry: cubit.retry,
        );

      case StudentResultsStatus.success:
        final StudentEntity? student = state.student;

        if (student == null) {
          return StudentsFailureState(
            title: 'تعذّر تحميل نتائج الطالب',
            message: 'ارجع إلى الإعدادات واختر الطالب مرة أخرى.',
            onRetry: cubit.retry,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            StudentProfileCard(student: student),
            verticalSpace(16),
            if (state.results.isEmpty)
              const AppNoticeCard(
                title: 'لا توجد نتائج مسجلة',
                message:
                    'ستظهر نتائج امتحانات الطالب هنا بعد إتمام أول امتحان.',
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: state.results.length,
                itemBuilder: (BuildContext context, int index) =>
                    StudentResultCard(result: state.results[index]),
                separatorBuilder: (BuildContext context, int index) =>
                    verticalSpace(12),
              ),
          ],
        );
    }
}
