import 'package:bta3_physia_admin/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/courses_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/courses_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/courses_screen_content_widgets/courses_access_filter.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/courses_screen_content_widgets/courses_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CoursesScreenContent extends StatelessWidget {
  const CoursesScreenContent({super.key});

  static const double _bottomContentInset = 128;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CoursesCubit, CoursesState>(
      builder: (BuildContext context, CoursesState state) {
        final CoursesCubit cubit = context.read<CoursesCubit>();

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                child: CustomScreenHeader(
                  title: 'الكورسات',
                  subtitle: 'إدارة الكورسات والاشتراكات',
                  isRefreshing: state.isRefreshing,
                  onRefresh: cubit.refresh,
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
                      CourseAccessFilter(
                        selected: state.selectedAccess,
                        onSelected: cubit.selectAccess,
                      ),
                      verticalSpace(16),
                      CustomButton(
                        text: 'إضافة كورس',
                        onPressed: () => _openCreateCourse(context, cubit),
                        height: 52.h,
                        background: ColorPalette.accent,
                        foreground: ColorPalette.textPrimary,
                        borderRadius: 24.r,
                        textStyle: AppTextStyle.font18TextPrimaryBoldTajawal(),
                        prefixIcon: Icon(
                          Icons.add_rounded,
                          size: 20.r,
                          color: ColorPalette.textPrimary,
                        ),
                      ),
                      verticalSpace(22),
                      Text(
                        state.sectionTitle,
                        textAlign: TextAlign.start,
                        style: AppTextStyle.font20TextLightBoldTajawal(),
                      ),
                      verticalSpace(16),
                      CoursesBody(
                        state: state,
                        onOpenCourse: (CourseModel course) =>
                            _openCourseDetails(context, cubit, course),
                        onRetry: cubit.load,
                      ),
                      if (state.selectedAccess == CourseAccess.free &&
                          state.status == CoursesStatus.success &&
                          state.visibleCourses.isNotEmpty) ...[
                        verticalSpace(14),
                        const AppInfoCard(
                          text: 'المجاني متاح لطلاب الصف، ولا تُحسب له اشتراكات تفعيل.',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openCreateCourse(
    BuildContext context,
    CoursesCubit cubit,
  ) async {
    final CourseDetailsCubit detailsCubit = getIt<CourseDetailsCubit>()
      ..beginCreateCourse();

    await Navigator.of(context)
        .pushNamed(RouteNames.courseDataScreen, arguments: detailsCubit);

    await detailsCubit.close();

    if (!context.mounted) return;
    await cubit.refresh();
  }

  Future<void> _openCourseDetails(
    BuildContext context,
    CoursesCubit cubit,
    CourseModel course,
  ) async {
    final CourseDetailsCubit detailsCubit = getIt<CourseDetailsCubit>()
      ..load(course.id);

    await Navigator.of(context)
        .pushNamed(RouteNames.courseDetailsScreen, arguments: detailsCubit);

    await detailsCubit.close();

    if (!context.mounted) return;
    await cubit.refresh();
  }
}
