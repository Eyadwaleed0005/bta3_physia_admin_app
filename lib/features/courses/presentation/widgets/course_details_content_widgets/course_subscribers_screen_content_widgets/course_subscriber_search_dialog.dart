import 'dart:async';

import 'package:bta3_physia_admin/core/helper/spacer.dart';
import 'package:bta3_physia_admin/core/style/app_color.dart';
import 'package:bta3_physia_admin/core/style/textstyles.dart';
import 'package:bta3_physia_admin/core/widgets/app_info_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_loading_indicator.dart';
import 'package:bta3_physia_admin/core/widgets/app_notice_card.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_button.dart';
import 'package:bta3_physia_admin/core/widgets/custom_dialog.dart';
import 'package:bta3_physia_admin/core/widgets/custom_search_bar.dart';
import 'package:bta3_physia_admin/features/courses/data/models/course_model.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia_admin/features/courses/presentation/cubit/course_details_state.dart';
import 'package:bta3_physia_admin/features/courses/presentation/widgets/course_dialogs/course_dialogs.dart';
import 'package:bta3_physia_admin/features/students/data/models/student_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Future<StudentModel?> showCourseSubscriberSearchDialog(
  BuildContext context,
) async {
  final CourseDetailsCubit cubit = context.read<CourseDetailsCubit>();

  cubit.clearSearch();
  unawaited(cubit.loadStudentsForSearch());

  final StudentModel? selectedStudent = await showDialog<StudentModel>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => BlocProvider<CourseDetailsCubit>.value(
      value: cubit,
      child: const CustomDialog(
        title: 'أدخل بريد الطالب',
        subtitle: 'راجع البيانات قبل المتابعة',
        type: CustomDialogType.notice,
        showPrimaryButton: false,
        body: CourseSubscriberSearchBody(),
      ),
    ),
  );

  cubit.clearSearch();

  return selectedStudent;
}

class CourseSubscriberSearchBody extends StatefulWidget {
  const CourseSubscriberSearchBody({super.key});

  @override
  State<CourseSubscriberSearchBody> createState() =>
      _CourseSubscriberSearchBodyState();
}

class _CourseSubscriberSearchBodyState
    extends State<CourseSubscriberSearchBody> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseDetailsCubit, CourseDetailsState>(
      builder: (BuildContext context, CourseDetailsState state) {
        final CourseDetailsCubit cubit = context.read<CourseDetailsCubit>();
        final CourseModel? course = state.selectedCourse;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'تفعيل كورس لطالب',
              textAlign: TextAlign.center,
              style: AppTextStyle.font16TextLightBoldTajawal(),
            ),
            verticalSpace(4),
            Text(
              course!.title,
              textAlign: TextAlign.center,
              style: AppTextStyle.font13TextHighLightBoldTajawal(),
            ),
            verticalSpace(14),
            CustomSearchBar(
              controller: _controller,
              hintText: 'nour@example.com',
              onChanged: cubit.updateSearchQuery,
            ),
            verticalSpace(14),
            _buildResults(context, cubit, state),
          ],
        );
      },
    );
  }

  Widget _buildResults(
    BuildContext context,
    CourseDetailsCubit cubit,
    CourseDetailsState state,
  ) {
    switch (state.searchStatus) {
      case CourseSearchStatus.loading:
        return const Center(
          child: AppLoadingIndicator(
            color: ColorPalette.teal200,
            size: 16,
            title: 'جارٍ تحميل الطلاب',
          ),
        );

      case CourseSearchStatus.idle:
        return const AppInfoCard(
          color: ColorPalette.panelGlass,
          text: 'ابحث بحساب الطالب لتغيير حالة الطالب لهذا الكورس',
        );

      case CourseSearchStatus.failure:
        return AppNoticeCard(
          title: 'تعذّر تحميل الطلاب',
          message: state.studentsErrorMessage ?? 'أعد المحاولة.',
          footer: CustomButton(
            text: 'إعادة المحاولة',
            onPressed: cubit.loadStudentsForSearch,
            height: 44.h,
            background: ColorPalette.accent,
            foreground: ColorPalette.textPrimary,
            borderRadius: 22.r,
            textStyle: AppTextStyle.font13TextLightSemiBoldTajawal().copyWith(
              color: ColorPalette.textPrimary,
            ),
          ),
        );

      case CourseSearchStatus.noStudents:
        return const AppNoticeCard(
          title: 'لا يوجد طلاب لاختيارهم',
          message: 'لم ينشئ أي طالب حسابًا في هذا الصف بعد.',
        );

      case CourseSearchStatus.noResults:
        return const AppNoticeCard(
          title: 'لا توجد نتائج',
          message: 'لا يوجد طالب في صف الكورس بهذا الاسم أو البريد الإلكتروني.',
        );

      case CourseSearchStatus.results:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemBuilder: (context, index) {
                final StudentModel student = state.searchResults[index];

                return _SearchResultTile(
                  student: student,
                  studentLabel: cubit.enrollmentLabel(student),
                  isSubscribed: cubit.isStudentSubscribed(student),
                  onTap: () => _enrollStudent(cubit, student),
                );
              },
              separatorBuilder: (context, index) => verticalSpace(10),
              itemCount: state.searchResults.length,
            ),
          ],
        );
    }
  }

  Future<void> _enrollStudent(
    CourseDetailsCubit cubit,
    StudentModel student,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();

    final CourseModel? course = cubit.state.selectedCourse;
    final EnrollmentOutcome? blocker = cubit.validateEnrollment(student);

    if (blocker != null) {
      switch (blocker) {
        case EnrollmentOutcome.gradeMismatch:
          await showCourseEnrollmentMismatchDialog(
            context,
            courseGradeLabel: course?.gradeLabel ?? 'الصف الدراسي',
            studentGradeLabel: student.gradeLabel,
          );
        case EnrollmentOutcome.alreadySubscribed:
          showAppToast(context, message: 'الطالب مشترك بالفعل في هذا الكورس');
        case EnrollmentOutcome.failure:
          showAppToast(
            context,
            message: cubit.state.courseErrorMessage ?? 'تعذّر تفعيل الاشتراك',
            icon: Icons.error_outline_rounded,
          );
        case EnrollmentOutcome.enrolled:
          break;
      }
      return;
    }

    final bool confirmed = await showCourseEnrollmentConfirmDialog(
      context,
      studentName: student.name,
      studentEmail: student.email,
      courseTitle: course?.title ?? 'الكورس',
      gradeLabel: course?.gradeLabel ?? student.gradeLabel,
    );

    if (!confirmed || !mounted) return;

    // The subscribers screen performs the enrollment after both dialogs close,
    // so the search dialog does not stay open behind the confirmation.
    Navigator.of(context).pop(student);
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({
    required this.student,
    required this.studentLabel,
    required this.isSubscribed,
    required this.onTap,
  });

  final StudentModel student;
  final String studentLabel;
  final bool isSubscribed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(16.r);
    final Color statusColor = student.isActive
        ? ColorPalette.teal200
        : ColorPalette.orange300;

    return Material(
      color: ColorPalette.fieldFill,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: ColorPalette.fieldBorder, width: 1.w),
          ),
          child: Row(
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                decoration: const BoxDecoration(
                  color: ColorPalette.panelGlass,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  size: 20.r,
                  color: ColorPalette.teal200,
                ),
              ),
              horizontalSpace(10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          student.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.font15TextLightBoldTajawal(),
                        ),
                        horizontalSpace(6),
                        Text(
                          studentLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.font11TextHighlightBoldTajawal()
                              .copyWith(
                                color: isSubscribed
                                    ? ColorPalette.teal200
                                    : ColorPalette.orange300,
                              ),
                        ),
                      ],
                    ),
                    verticalSpace(2),
                    Text(
                      student.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.font12TextMutedRegularTajawal(),
                    ),
                    verticalSpace(4),
                    Row(
                      children: [
                        Text(
                          student.gradeLabel,
                          style: AppTextStyle.font11TextMutedRegularTajawal(),
                        ),
                        horizontalSpace(8),
                        Text(
                          student.statusLabel,
                          style: AppTextStyle.font11TextHighlightBoldTajawal()
                              .copyWith(color: statusColor),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
