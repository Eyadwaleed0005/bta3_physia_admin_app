import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/args/lesson_args.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/view_lessons_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/view_lessons_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lessons_state/lessons_empty_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lessons_state/lessons_failure_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lessons_state/lessons_loading_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lessons_state/lessons_success_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonsScreenContent extends StatelessWidget {
  const LessonsScreenContent({super.key, required this.args});

  final LessonsScreenArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ViewLessonsCubit, ViewLessonsState>(
      builder: (BuildContext context, ViewLessonsState state) {
        final ViewLessonsCubit cubit = context.read<ViewLessonsCubit>();

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: CustomScreenHeader(
                title: 'حصص الكورس',
                subtitle: 'المحتوى والمذكرات والتدريبات',
                onBack: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 28.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      args.courseTitle.trim().isEmpty
                          ? 'حصص الكورس'
                          : args.courseTitle,
                      style: AppTextStyle.font20TextLightBoldTajawal(),
                    ),
                    verticalSpace(4),
                    Text(
                      _lessonsLabel(state),
                      style: AppTextStyle.font13TextMutedRegularTajawal(),
                    ),
                    verticalSpace(14),
                    CustomButton(
                      text: '+ إضافة حصة',
                      onPressed: () => _openAddLessonData(context, cubit),
                      height: 52.h,
                      background: ColorPalette.accent,
                      foreground: ColorPalette.textPrimary,
                      borderRadius: 24.r,
                      textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
                    ),
                    verticalSpace(16),
                    _buildBody(context, cubit, state),
                    verticalSpace(16),
                    if (state is ViewLessonsSuccess)
                      CustomSecondaryButton(
                        text: 'العودة للكورس',
                        onPressed: () => Navigator.of(context).pop(),
                        height: 52.h,
                        backgroundColor: ColorPalette.panelGlass,
                        borderColor: ColorPalette.fieldBorder,
                        borderWidth: 1,
                        borderRadius: 24.r,
                        foregroundColor: ColorPalette.textLight,
                        textStyle: AppTextStyle.font15TextLightBoldTajawal(),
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

  Widget _buildBody(
    BuildContext context,
    ViewLessonsCubit cubit,
    ViewLessonsState state,
  ) {
    return switch (state) {
      ViewLessonsInitial() ||
      ViewLessonsLoading() => const LessonsLoadingState(),
      ViewLessonsFailure(:final error) => LessonsFailureState(
        message: error.message,
        onRetry: cubit.retry,
      ),
      ViewLessonsSuccess(:final lessons) when lessons.isEmpty =>
        const LessonsEmptyState(),
      ViewLessonsSuccess(:final lessons) => LessonsSuccessState(
        lessons: lessons,
        onLessonTap: (lesson) =>
            _openEditLessonData(context, cubit, lessonId: lesson.lessonId),
      ),
    };
  }

  String _lessonsLabel(ViewLessonsState state) {
    return switch (state) {
      ViewLessonsInitial() || ViewLessonsLoading() => 'جاري التحضير…',
      ViewLessonsFailure() => 'تعذّر التحميل',
      ViewLessonsSuccess(:final lessons) => LessonModel.countLabel(
        lessons.length,
      ),
    };
  }

  Future<void> _openAddLessonData(
    BuildContext context,
    ViewLessonsCubit cubit,
  ) async {
    await Navigator.of(context).pushNamed(
      RouteNames.lessonCreateScreen,
      arguments: LessonDataScreenArgs(
        courseId: args.courseId,
        courseTitle: args.courseTitle,
      ),
    );

    if (!context.mounted) return;

    await cubit.initialize(courseId: args.courseId);
  }

  Future<void> _openEditLessonData(
    BuildContext context,
    ViewLessonsCubit cubit, {
    String? lessonId,
  }) async {
    await Navigator.of(context).pushNamed(
      RouteNames.lessonEditScreen,
      arguments: LessonDataScreenArgs(
        courseId: args.courseId,
        courseTitle: args.courseTitle,
        lessonId: lessonId,
      ),
    );

    if (!context.mounted) return;

    await cubit.initialize(courseId: args.courseId);
  }
}
