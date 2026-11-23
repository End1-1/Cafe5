import 'package:flutter/material.dart';
import 'package:kitchen_service_ready/features/auth/pin_screen.dart';

class AppNavigator {
  static final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();

  static void goToPin({bool clearStack = true}) {
    final nav = key.currentState;
    if (nav == null) return;
    if (clearStack) {
      nav.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PinScreen()),
        (_) => false,
      );
    } else {
      nav.push(MaterialPageRoute(builder: (_) => const PinScreen()));
    }
  }
}
