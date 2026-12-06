import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'p_snack.dart';

/// Snackbars for code without a [BuildContext] (controllers). All use [PSnack]'s look.
class PLoaders {
  PLoaders._();

  static void hideSnackBar() => ScaffoldMessenger.of(Get.context!).hideCurrentSnackBar();

  static String _join(String title, String message) => message.isEmpty ? title : '$title. $message';

  static void toast(String message) => PSnack.show(Get.context!, message);

  static void success({required String title, String message = ''}) =>
      PSnack.show(Get.context!, _join(title, message), kind: PSnackKind.success);

  static void warning({required String title, String message = ''}) =>
      PSnack.show(Get.context!, _join(title, message), kind: PSnackKind.warning);

  static void error({required String title, String message = ''}) =>
      PSnack.show(Get.context!, _join(title, message), kind: PSnackKind.error);
}
