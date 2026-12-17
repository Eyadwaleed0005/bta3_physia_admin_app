import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/home/presentation/cubit/home_cubit.dart';
import 'package:bta3_physia_admin/features/home/presentation/cubit/home_state.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_screen_content_widgets/courses_overview_section.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_screen_content_widgets/students_overview_section.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_states/home_loading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeScreenContent extends StatelessWidget {
  const HomeScreenContent({super.key});

  static const double _bottomContentInset = 128;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (BuildContext context, HomeState state) {
          final HomeCubit cubit = context.read<HomeCubit>();

          return Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                child: CustomScreenHeader(
                  title: 'لوحة التحكم',
                  subtitle: 'أهلًا، مستر جمال محمد',
                  isRefreshing: state.isRefreshing,
                  onRefresh: cubit.refresh,
                ),
              ),

              verticalSpace(18),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    20.w,
                    0,
                    20.w,
                    _bottomContentInset.h,
                  ),
                  child: state.isInitialLoading
                      ? const HomeLoadingState()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            StudentsOverviewSection(
                              status: state.studentsStatus,
                              students: state.students,
                              errorMessage: state.studentsErrorMessage,
                              onRetry: cubit.retryStudents,
                            ),
                            verticalSpace(22),
                            CoursesOverviewSection(
                              status: state.coursesStatus,
                              courses: state.courses,
                              errorMessage: state.coursesErrorMessage,
                              onRetry: cubit.retryCourses,
                            ),
                          ],
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
