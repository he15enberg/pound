import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class DeviceUtils {
  DeviceUtils._();

  static void hideKeyboard(BuildContext context) => FocusScope.of(context).unfocus();

  static double getStatusBarHeight() => MediaQuery.of(Get.context!).padding.top;

  static double getBottomNavigationBarHeight() => kBottomNavigationBarHeight;

  static double getAppBarHeight() => kToolbarHeight;

  static double getKeyboardHeight() => MediaQuery.of(Get.context!).viewInsets.bottom;

  /// Light tap feedback (set ticked, button pressed).
  static Future<void> tapFeedback() => HapticFeedback.lightImpact();

  /// Stronger feedback (rest timer done, workout finished).
  static Future<void> successFeedback() => HapticFeedback.mediumImpact();
}
