import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/core/widgets/app_toast.dart';
import 'package:bta3_physia_admin/core/widgets/custom_screen_header.dart';
import 'package:bta3_physia_admin/features/live/presentation/cubit/live_session_cubit.dart';
import 'package:bta3_physia_admin/features/live/presentation/cubit/live_session_state.dart';
import 'package:bta3_physia_admin/features/live/presentation/widgets/live_dialogs/live_dialogs.dart';
import 'package:bta3_physia_admin/features/live/presentation/widgets/live_screen_content_widgets/live_screen_content_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LiveScreenContent extends StatelessWidget {
  const LiveScreenContent({super.key});

  static const double _bottomContentInset = 24;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LiveSessionCubit, LiveSessionState>(
      builder: (BuildContext context, LiveSessionState state) {
        final LiveSessionCubit cubit = context.read<LiveSessionCubit>();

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
                    title: 'البث الحالي',
                    subtitle: 'بث مباشر لكل صف دراسي',
                    onBack: state.isDeleting
                        ? () {}
                        : () => Navigator.of(context).pop(),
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
                    child: LiveScreenContentBody(
                      state: state,
                      onRetry: () => cubit.refreshLiveSessions(),
                      onEnd: (String gradeId) =>
                          _endLive(context, cubit, gradeId),
                      onCreate: () => _openForm(context, cubit),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openForm(BuildContext context, LiveSessionCubit cubit) async {
    if (cubit.state.grades.isEmpty && !cubit.state.isGradesLoading) {
      await cubit.loadGrades();
    }

    if (!context.mounted) return;

    Navigator.of(context)
        .pushNamed(RouteNames.liveFormScreen, arguments: cubit);
  }

  Future<void> _endLive(
    BuildContext context,
    LiveSessionCubit cubit,
    String gradeId,
  ) async {
    final bool? confirmed = await showLiveEndDialog(context);

    if (confirmed != true || !context.mounted) return;

    final bool deleted = await cubit.deleteLiveSession(gradeId: gradeId);

    if (!context.mounted) return;

    showAppToast(
      context,
      message: deleted
          ? 'تم إنهاء البث'
          : cubit.state.errorModel?.message ??
                'تعذّر إنهاء البث، حاول مرة أخرى',
      icon: deleted ? Icons.stop_circle_outlined : Icons.error_outline_rounded,
    );
  }
}
