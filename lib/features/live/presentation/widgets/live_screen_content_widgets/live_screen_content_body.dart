import 'package:bta3_physia_admin/features/live/domain/entities/live_session_entity.dart';
import 'package:bta3_physia_admin/features/live/presentation/cubit/live_session_state.dart';
import 'package:bta3_physia_admin/features/live/presentation/widgets/live_states/live_empty_state.dart';
import 'package:bta3_physia_admin/features/live/presentation/widgets/live_states/live_failure_state.dart';
import 'package:bta3_physia_admin/features/live/presentation/widgets/live_states/live_loading_state.dart';
import 'package:bta3_physia_admin/features/live/presentation/widgets/live_states/live_success_state.dart';
import 'package:flutter/material.dart';

class LiveScreenContentBody extends StatelessWidget {
  const LiveScreenContentBody({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onEnd,
    required this.onCreate,
  });

  final LiveSessionState state;
  final VoidCallback onRetry;
  final VoidCallback onEnd;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final isInitialLoading =
        state.livesessionStatus == LiveSessionStatus.initial ||
        state.livesessionStatus == LiveSessionStatus.loading;
    final isFail = state.livesessionStatus == LiveSessionStatus.failure;
    final isLoaded = state.livesessionStatus == LiveSessionStatus.loaded;

    if (isInitialLoading) {
      return const LiveLoadingState();
    }

    if (isFail) {
      return LiveFailureState(
        message:
            state.errorModel?.message ??
            'تأكد من الاتصال بالإنترنت وأعد المحاولة.',
        onRetry: onRetry,
      );
    }

    if (isLoaded) {
      final LiveSessionEntity live = state.liveSession!;

      return LiveSuccessState(
        live: live,
        gradeName: state.gradeById(live.gradeId)?.name ?? live.gradeId,
        onEnd: onEnd,
      );
    }

    return LiveEmptyState(onCreate: onCreate);
  }
}
