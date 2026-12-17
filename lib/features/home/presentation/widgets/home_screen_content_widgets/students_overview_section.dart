import 'package:bta3_physia_admin/core/widgets/app_shimmer.dart';
import 'package:bta3_physia_admin/features/home/data/models/students_overview_model.dart';
import 'package:bta3_physia_admin/features/home/presentation/cubit/home_state.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_states/home_empty_state.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_screen_content_widgets/student_total_card.dart';
import 'package:bta3_physia_admin/features/home/presentation/widgets/home_states/home_failure_state.dart';
import 'package:flutter/material.dart';

class StudentsOverviewSection extends StatelessWidget {
  const StudentsOverviewSection({
    super.key,
    required this.status,
    required this.onRetry,
    this.students,
    this.errorMessage,
  });

  final HomeSectionStatus status;
  final StudentsOverviewModel? students;
  final String? errorMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case HomeSectionStatus.loading:
        return const AppShimmer(child: AppSkeletonBox(height: 112, radius: 24));

      case HomeSectionStatus.empty:
        return HomeEmptyState(
          title: 'لسه مفيش طلاب',
          message: 'أول ما طالب ينتش حسابو، العدد هيتظهر هنا',
        );

      case HomeSectionStatus.failure:
        return HomeFailureState(
          title: 'تعذّر تحميل عدد الطلاب',
          message:
              errorMessage ?? 'حصل خطأ أثناء تحميل عدد الطلاب. حاول مرة أخرى.',
          onRetry: onRetry,
        );

      case HomeSectionStatus.success:
        return StudentTotalCard(students: students);
    }
  }
}
