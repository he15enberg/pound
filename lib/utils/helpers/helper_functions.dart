import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HelperFunctions {
  HelperFunctions._();

  static bool isDarkMode(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

  static double screenHeight() => MediaQuery.of(Get.context!).size.height;

  static double screenWidth() => MediaQuery.of(Get.context!).size.width;

  /// Midnight at the start of [d].
  static DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Monday 00:00 of the week containing [d].
  static DateTime startOfWeek(DateTime d) => startOfDay(d).subtract(Duration(days: d.weekday - DateTime.monday));

  /// ISO-8601 week number (weeks start Monday; week 1 contains the first Thursday).
  static int isoWeek(DateTime d) {
    final thursday = startOfDay(d).add(Duration(days: DateTime.thursday - d.weekday));
    final firstOfYear = DateTime(thursday.year);
    return 1 + thursday.difference(firstOfYear).inDays ~/ 7;
  }

  static bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
}
