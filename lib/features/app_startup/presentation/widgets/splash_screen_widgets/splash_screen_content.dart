import 'package:bta3_physia_admin/app/routes/app_images_routes.dart';
import 'package:bta3_physia_admin/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia_admin/features/app_startup/presentation/cubit/app_startup_cubit.dart';
import 'package:bta3_physia_admin/features/app_startup/presentation/cubit/app_startup_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';

class SplashScreenContent extends StatefulWidget {
  const new({super.key});

  @override
  State<SplashScreenContent> createState() => _SplashScreenContentState();
}

class _SplashScreenContentState extends State<SplashScreenContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AppStartupCubit, AppStartupState>(
      listenWhen: (previous, current) {
        return current is AppStartupCompleted;
      },
      listener: (context, state) {
        if (state is AppStartupCompleted) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            RouteNames.mainNavigationScreen,
            (route) => false,
          );
        }
      },
      child: SizedBox.expand(
        child: Lottie.asset(
          AppImage().splash,
          controller: _controller,
          fit: BoxFit.cover,
          alignment: Alignment.center,
          onLoaded: (composition) {
            _controller.duration = composition.duration * 2;

            _controller.forward();

            Future.delayed(
              _controller.duration! + const Duration(milliseconds: 600),
              () {
                if (context.mounted) {
                  context.read<AppStartupCubit>().completeStartup();
                }
              },
            );
          },
        ),
      ),
    );
  }
}
