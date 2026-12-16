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
import 'package:bta3_physia_admin/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_details_screen_content_widgets/course_details_body.dart';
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

        return PopScope(
          canPop: !state.isDeleting,
          child: AbsorbPointer(
            absorbing: state.isDeleting,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 12.h,
                  ),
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
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    CourseDetailsCubit cubit,
    CourseDetailsState state,
  ) {
    final CourseEntity? course = state.course;

    if (state.status == CourseDetailsStatus.failure) {
      return AppNoticeCard(
        title: 'تعذّر تحميل تفاصيل الكورس',
        message:
            state.errorMessage ??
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
    } else if (state.status == CourseDetailsStatus.loading || course == null) {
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

    return CourseDetailsBody(
      state: state,
      course: course,
      gradeLabel: state.gradeLabel,
      onOpenLessons: () => _openLessons(context, cubit, course),
      onOpenSettings: () => _openSettings(context, cubit, course),
      onOpenSubscribers: () => _openSubscribers(context, cubit, course),
      onDelete: () => _deleteCourse(context, cubit, course),
    );
  }

  Future<void> _openLessons(
    BuildContext context,
    CourseDetailsCubit cubit,
    CourseEntity course,
  ) async {
    await Navigator.of(context).pushNamed(
      RouteNames.lessonsScreen,
      arguments: LessonsScreenArgs(
        courseId: course.courseId,
        courseTitle: course.name,
      ),
    );

    if (!context.mounted) return;

    await cubit.refreshCourse();
  }

  Future<void> _openSettings(
    BuildContext context,
    CourseDetailsCubit cubit,
    CourseEntity course,
  ) async {
    await Navigator.of(context)
        .pushNamed(RouteNames.courseSettingsScreen, arguments: course.courseId);

    if (!context.mounted) return;

    await cubit.refreshCourse();
  }

  Future<void> _openSubscribers(
    BuildContext context,
    CourseDetailsCubit cubit,
    CourseEntity course,
  ) async {
    await Navigator.of(
      context,
    ).pushNamed(RouteNames.courseSubscribersScreen, arguments: course.courseId);

    if (!context.mounted) return;

    await cubit.refreshCourse();
  }

  Future<void> _deleteCourse(
    BuildContext context,
    CourseDetailsCubit cubit,
    CourseEntity course,
  ) async {
    final bool confirmed = await showCourseDeleteDialog(
      context,
      courseTitle: course.name,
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
        message: cubit.state.errorMessage ?? 'تعذّر حذف الكورس، حاول مرة أخرى',
        icon: Icons.error_outline_rounded,
      );
    }
  }
}
