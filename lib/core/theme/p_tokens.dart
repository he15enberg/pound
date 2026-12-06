import 'package:flutter/material.dart';

import '../../utils/constants/colors.dart';

/// Pound design tokens ("Mono Pro"): the one place for colours, spacing and radii.
///
/// Mostly greys. Colour only carries meaning: [done] (green), [rest] (amber), [danger] (red).
/// The main action uses [inverse]: white in dark mode, black in light mode.
///
/// Widgets read colours through `context.p` and use [PSpacing] / [PRadius] for sizes.
/// No `isDark ? … : …` and no raw `Color(…)` in screens.
@immutable
class PColors extends ThemeExtension<PColors> {
  const PColors({
    required this.bg,
    required this.surface1,
    required this.surface2,
    required this.surface3,
    required this.border,
    required this.borderStrong,
    required this.text,
    required this.textMuted,
    required this.textFaint,
    required this.inverse,
    required this.onInverse,
    required this.done,
    required this.doneSoft,
    required this.onDone,
    required this.rest,
    required this.restSoft,
    required this.danger,
    required this.dangerSoft,
    required this.scrim,
    required this.musclePrimary,
    required this.muscleSecondary,
    required this.muscleInactive,
  });

  /// Page background.
  final Color bg;

  /// Cards and list containers.
  final Color surface1;

  /// Inputs, nested blocks, pressed states.
  final Color surface2;

  /// Chips, raised elements on a card.
  final Color surface3;

  /// Hairline borders and dividers.
  final Color border;

  /// Outlines that must be visible (unchecked boxes, dashed placeholders).
  final Color borderStrong;

  final Color text;

  /// Secondary text: captions, labels, units.
  final Color textMuted;

  /// Disabled text and placeholders.
  final Color textFaint;

  /// Main action background (white on dark, black on light) and selected states.
  final Color inverse;

  /// Text and icons on [inverse].
  final Color onInverse;

  /// Completed set / day, streaks.
  final Color done;

  /// Tinted background of completed rows.
  final Color doneSoft;

  /// Icons on [done] (the tick).
  final Color onDone;

  /// Rest timer.
  final Color rest;

  /// Tinted background of the rest timer.
  final Color restSoft;

  /// Missed days, delete, errors.
  final Color danger;
  final Color dangerSoft;

  /// Behind modal sheets and dialogs.
  final Color scrim;

  final Color musclePrimary;
  final Color muscleSecondary;
  final Color muscleInactive;

  static final dark = PColors(
    bg: AppColors.dark0,
    surface1: AppColors.dark1,
    surface2: AppColors.dark2,
    surface3: AppColors.dark4,
    border: AppColors.dark3,
    borderStrong: AppColors.dark5,
    text: AppColors.dark9,
    textMuted: AppColors.dark7,
    textFaint: AppColors.dark6,
    inverse: AppColors.dark9,
    onInverse: AppColors.dark0,
    done: AppColors.doneDark,
    doneSoft: AppColors.doneDark.withValues(alpha: 0.07),
    onDone: const Color(0xFF04140B),
    rest: AppColors.restDark,
    restSoft: AppColors.restDark.withValues(alpha: 0.08),
    danger: AppColors.dangerDark,
    dangerSoft: AppColors.dangerDark.withValues(alpha: 0.1),
    scrim: Colors.black.withValues(alpha: 0.6),
    musclePrimary: AppColors.musclePrimaryDark,
    muscleSecondary: AppColors.muscleSecondaryDark,
    muscleInactive: AppColors.muscleInactiveDark,
  );

  static final light = PColors(
    bg: AppColors.light0,
    surface1: AppColors.light1,
    surface2: AppColors.light2,
    surface3: AppColors.light3,
    border: AppColors.light3,
    borderStrong: AppColors.light5,
    text: AppColors.light9,
    textMuted: AppColors.light7,
    textFaint: AppColors.light6,
    inverse: AppColors.light9,
    onInverse: AppColors.light0,
    done: AppColors.doneLight,
    doneSoft: AppColors.doneLight.withValues(alpha: 0.06),
    onDone: Colors.white,
    rest: AppColors.restLight,
    restSoft: AppColors.restLight.withValues(alpha: 0.07),
    danger: AppColors.dangerLight,
    dangerSoft: AppColors.dangerLight.withValues(alpha: 0.08),
    scrim: Colors.black.withValues(alpha: 0.35),
    musclePrimary: AppColors.musclePrimaryLight,
    muscleSecondary: AppColors.muscleSecondaryLight,
    muscleInactive: AppColors.muscleInactiveLight,
  );

  List<Color> get _all => [
    bg, surface1, surface2, surface3, border, borderStrong, text, textMuted, textFaint, inverse, onInverse, //
    done, doneSoft, onDone, rest, restSoft, danger, dangerSoft, scrim, musclePrimary, muscleSecondary, muscleInactive,
  ];

  static PColors _fromList(List<Color> c) => PColors(
    bg: c[0],
    surface1: c[1],
    surface2: c[2],
    surface3: c[3],
    border: c[4],
    borderStrong: c[5],
    text: c[6],
    textMuted: c[7],
    textFaint: c[8],
    inverse: c[9],
    onInverse: c[10],
    done: c[11],
    doneSoft: c[12],
    onDone: c[13],
    rest: c[14],
    restSoft: c[15],
    danger: c[16],
    dangerSoft: c[17],
    scrim: c[18],
    musclePrimary: c[19],
    muscleSecondary: c[20],
    muscleInactive: c[21],
  );

  @override
  PColors copyWith({Color? bg, Color? text, Color? inverse, Color? onInverse}) => PColors._fromList([
    bg ?? this.bg,
    ..._all.sublist(1, 6),
    text ?? this.text,
    ..._all.sublist(7, 9),
    inverse ?? this.inverse,
    onInverse ?? this.onInverse,
    ..._all.sublist(11),
  ]);

  @override
  PColors lerp(ThemeExtension<PColors>? other, double t) {
    if (other is! PColors) return this;
    final a = _all, b = other._all;
    return PColors._fromList([for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!]);
  }
}

/// Spacing scale (logical pixels), 4-pt grid.
abstract final class PSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double section = 32;

  /// Left/right padding of page content.
  static const double page = 18;
}

/// Corner radii.
abstract final class PRadius {
  /// Inputs, checkboxes, small chips.
  static const double sm = 8;

  /// Week-strip days, tiles.
  static const double md = 10;

  /// Cards, sheets.
  static const double lg = 16;

  /// Buttons and pills.
  static const double pill = 999;

  static BorderRadius get card => BorderRadius.circular(lg);
}

/// Animation timings.
abstract final class PMotion {
  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 200);
  static const curve = Curves.easeOutCubic;
}

/// `context.p.surface1` etc.
extension PTokensContext on BuildContext {
  PColors get p => Theme.of(this).extension<PColors>() ?? PColors.dark;
}
