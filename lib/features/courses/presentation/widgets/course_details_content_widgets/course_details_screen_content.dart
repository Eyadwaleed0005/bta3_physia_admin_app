import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_shimmer.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_draft.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_details_content_widgets/course_details_body.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_dialogs/course_dialogs.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/args/lesson_args.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseDetailsScreenContent extends StatelessWidget {
  const CourseDetailsScreenContent({super.key});

  static const double _bottomContentInset = 24;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseDetailsCubit, CourseDetailsState>(
      builder: (BuildContext context, CourseDetailsState state) {
        final CourseDetailsCubit cubit = context.read<CourseDetailsCubit>();

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: CustomScreenHeader(
                title: 'الكورسات',
                subtitle: 'إدارة الكورسات والاشتراكات',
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
                child: _buildBody(context, cubit, state),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    CourseDetailsCubit cubit,
    CourseDetailsState state,
  ) {
    final CourseModel? course = state.selectedCourse;

    if (state.courseStatus == CourseStatus.failure) {
      return AppNoticeCard(
        title: 'تعذّر تحميل تفاصيل الكورس',
        message:
            state.courseErrorMessage ??
            'تعذّر تحميل بيانات الكورس أو اشتراكاته. يمكنك إعادة المحاولة.',
        footer: CustomButton(
          text: 'إعادة المحاولة',
          onPressed: cubit.retry,
          height: 48.h,
          background: ColorPalette.accent,
          foreground: ColorPalette.textPrimary,
          borderRadius: 24.r,
          textStyle: AppTextStyle.font14TextPrimaryBoldTajawal(),
        ),
      );
    } else if (state.courseStatus == CourseStatus.loading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Center(
            child: AppLoadingIndicator(
              color: ColorPalette.teal200,
              size: 18,
              title: 'جارٍ تحميل الكورس',
            ),
          ),
          verticalSpace(24),
          AppShimmer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppSkeletonBox(height: 190, radius: 24),
                verticalSpace(16),
                const AppSkeletonBox(height: 58),
                verticalSpace(10),
                const AppSkeletonBox(height: 58),
                verticalSpace(10),
                const AppSkeletonBox(height: 58),
                verticalSpace(16),
                const AppSkeletonBox(height: 52),
              ],
            ),
          ),
        ],
      );
    }

    final CourseModel loadedCourse = course!;

    return CourseDetailsBody(
      course: loadedCourse,
      onOpenLessons: () => _openLessons(context, cubit, loadedCourse),
      onOpenSettings: () => _openSettings(context, cubit),
      onOpenSubscribers: () => _openSubscribers(context, cubit),
      onDelete: () => _deleteCourse(context, cubit, loadedCourse),
    );
  }

  Future<void> _openLessons(
    BuildContext context,
    CourseDetailsCubit cubit,
    CourseModel course,
  ) async {
    await Navigator.of(context).pushNamed(
      RouteNames.lessonsScreen,
      arguments: LessonsScreenArgs(
        courseId: course.id,
        courseTitle: course.title,
      ),
    );

    if (!context.mounted) return;

    await cubit.refreshSelectedCourse();
  }

  Future<void> _openSettings(
    BuildContext context,
    CourseDetailsCubit cubit,
  ) async {
    final CourseModel? course = cubit.state.selectedCourse;

    if (course != null) {
      cubit.beginDataEdit(CourseDraft.fromCourse(course));
    }

    await Navigator.of(context)
        .pushNamed(RouteNames.courseSettingsScreen, arguments: cubit);
  }

  Future<void> _openSubscribers(
    BuildContext context,
    CourseDetailsCubit cubit,
  ) async {
    await Navigator.of(context)
        .pushNamed(RouteNames.courseSubscribersScreen, arguments: cubit);
  }

  Future<void> _deleteCourse(
    BuildContext context,
    CourseDetailsCubit cubit,
    CourseModel course,
  ) async {
    final bool confirmed = await showCourseDeleteDialog(
      context,
      courseTitle: course.title,
    );

    if (!confirmed || !context.mounted) return;

    final bool deleted = await cubit.deleteSelectedCourse();

    if (!context.mounted) return;

    if (deleted) {
      showAppToast(context, message: 'تم حذف الكورس');
      Navigator.of(context).pop();
    } else {
      showAppToast(
        context,
        message: 'تعذّر حذف الكورس، حاول مرة أخرى',
        icon: Icons.error_outline_rounded,
      );
    }
  }
}
