import 'package:flutter/material.dart';

import '../../utils/constants/constants.dart';

/// Number and label styles that sit outside Material's [TextTheme].
///
/// No colour is set: text inherits it (pass `color:` via copyWith for muted/done variants).
/// All use Geist Mono with tabular figures so digits don't shift while timers tick.
abstract final class PType {
  static const _tabular = [FontFeature.tabularFigures()];

  static TextStyle _mono(double size, FontWeight w, {double track = 0, double height = 1.1}) => TextStyle(
    fontFamily: AppConstants.monoFontFamily,
    fontSize: size,
    fontWeight: w,
    letterSpacing: track,
    height: height,
    fontFeatures: _tabular,
  );

  /// Workout clock, hero weights.
  static final numXL = _mono(48, FontWeight.w500, track: -1.6, height: 1);

  /// Stat tiles, rest countdown.
  static final numL = _mono(24, FontWeight.w500, track: -0.6);

  /// Set rows (kg, reps).
  static final numM = _mono(15, FontWeight.w500);

  /// Secondary numbers (previous set, targets).
  static final numS = _mono(12.5, FontWeight.w400);

  /// UPPERCASE micro labels: "SET", "KG", "MON", "THIS WEEK". Uppercase the string yourself.
  static final label = _mono(10.5, FontWeight.w500, track: 1.1, height: 1.2);
}
