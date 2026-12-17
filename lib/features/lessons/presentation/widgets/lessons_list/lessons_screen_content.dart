import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia_admin/features/lessons/data/models/lesson_model.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/lessons_cubit.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/cubit/lessons_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lessons_state/lessons_empty_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lessons_state/lessons_failure_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lessons_state/lessons_loading_state.dart';
import 'package:bta3_physia_admin/features/lessons/presentation/widgets/lessons_state/lessons_success_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonsScreenContent extends StatelessWidget {
  const LessonsScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LessonsCubit, LessonsState>(
      builder: (BuildContext context, LessonsState state) {
        final LessonsCubit cubit = context.read<LessonsCubit>();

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
                      state.courseTitle.trim().isEmpty
                          ? 'حصص الكورس'
                          : state.courseTitle,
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
                      onPressed: () =>
                          _openLessonData(context, cubit, create: true),
                      height: 52.h,
                      background: ColorPalette.accent,
                      foreground: ColorPalette.textPrimary,
                      borderRadius: 24.r,
                      textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
                    ),
                    verticalSpace(16),
                    _buildBody(context, cubit, state),
                    verticalSpace(16),
                    if (state.isLoaded)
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
    LessonsCubit cubit,
    LessonsState state,
  ) {
    if (state.status == LessonsStatus.loading) {
      return const LessonsLoadingState();
    }

    if (state.status == LessonsStatus.failure) {
      return LessonsFailureState(
        message:
            state.errorMessage ??
            'تعذّر تحميل حصص الكورس. تحقق من الاتصال وأعد المحاولة.',
        onRetry: cubit.retry,
      );
    }

    if (state.isEmpty) {
      return const LessonsEmptyState();
    }

    return LessonsSuccessState(
      lessons: state.lessons,
      onLessonTap: (LessonModel lesson) =>
          _openLessonData(context, cubit, lesson: lesson),
    );
  }

  String _lessonsLabel(LessonsState state) {
    if (state.status == LessonsStatus.loading) return 'جاري التحضير…';
    if (state.status == LessonsStatus.failure) return 'تعذّر التحميل';
    if (state.isEmpty) return 'لا توجد حصص';

    return LessonModel.countLabel(state.lessonCount);
  }

  void _openLessonData(
    BuildContext context,
    LessonsCubit cubit, {
    bool create = false,
    LessonModel? lesson,
  }) {
    if (create) {
      cubit.beginCreateLesson();
    } else if (lesson != null) {
      cubit.beginEditLesson(lesson);
    }

    Navigator.of(context)
        .pushNamed(RouteNames.lessonDataScreen, arguments: cubit);
  }
}
