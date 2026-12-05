import 'package:bta3_physia_admin/core/style/app_animations.dart';
import 'package:flutter/material.dart';

abstract final class AppTransition {
  const AppTransition._();

  static Route<dynamic> simpleTransition({
    required Widget screen,
    RouteSettings? settings,
  }) {
    return AppAnimations.screenFade(
      screen: screen,
      duration: 380,
      settings: settings,
    );
  }
}
