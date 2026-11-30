import 'package:bta3_physia_admin/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/dashboard_overview_model.dart';
import '../../data/models/dummy_dashboard_data.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(const HomeState());

  Future<void> load() async {
    if (isClosed) return;

    emit(const HomeState());
    await _fetch();
  }

  Future<void> refresh() async {
    if (isClosed) return;

    emit(state.copyWith(isRefreshing: true, clearError: true));
    await _fetch();
  }

  Future<void> _fetch() async {
    final Either<AppErrorModel, DashboardOverviewModel> result =
        await DummyDashboardData.load();

    if (isClosed) return;

    result.fold(
      (AppErrorModel error) => emit(
        state.copyWith(
          status: state.hasOverview ? HomeStatus.success : HomeStatus.failure,
          isRefreshing: false,
          errorMessage: error.message,
        ),
      ),
      (DashboardOverviewModel overview) => emit(
        HomeState(
          status: overview.hasDisplayData
              ? HomeStatus.success
              : HomeStatus.empty,
          overview: overview,
          isRefreshing: false,
        ),
      ),
    );
  }
}
