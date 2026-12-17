import 'package:bta3_physia_admin/features/grades/domain/entities/grade_entity.dart';
import 'package:bta3_physia_admin/features/grades/presentation/cubit/grades_cubit.dart';
import 'package:bta3_physia_admin/features/grades/presentation/cubit/grades_state.dart';
import 'package:bta3_physia_admin/features/grades/presentation/widgets/grades_states/grades_empty_state.dart';
import 'package:bta3_physia_admin/features/grades/presentation/widgets/grades_states/grades_failure_state.dart';
import 'package:bta3_physia_admin/features/grades/presentation/widgets/grades_states/grades_loading_state.dart';
import 'package:bta3_physia_admin/features/grades/presentation/widgets/grades_states/grades_success_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GradesScreenContentBody extends StatelessWidget {
  const GradesScreenContentBody({
    super.key,
    required this.state,
    required this.onOpenGrade,
  });

  final GradesState state;
  final ValueChanged<GradeEntity> onOpenGrade;

  @override
  Widget build(BuildContext context) {
    final GradesCubit cubit = context.read<GradesCubit>();

    switch (state.status) {
      case GradesStatus.loading:
        return const GradesLoadingState();

      case GradesStatus.failure:
        return GradesFailureState(
          message:
              state.errorMessage ?? 'تأكد من الاتصال بالإنترنت وأعد المحاولة.',
          onRetry: cubit.load,
        );

      case GradesStatus.empty:
        return const GradesEmptyState();

      case GradesStatus.success:
        return GradesSuccessState(state: state, onOpenGrade: onOpenGrade);
    }
  }
}
