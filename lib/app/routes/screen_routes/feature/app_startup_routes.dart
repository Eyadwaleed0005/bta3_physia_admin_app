import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/features/app_startup/presentation/cubit/app_startup_cubit.dart';
import 'package:bta3_physia_admin/features/app_startup/presentation/screens/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class AppStartupRoutes {
  const AppStartupRoutes._();

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.splashScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) {
            return BlocProvider(
              create: (context) => AppStartupCubit(),
              child: const SplashScreen(),
            );
          },
        );

      default:
        return null;
    }
  }
}
