import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';
import '../../constants/constants.dart';

/// Containers that float or frame: sheets, dialogs, cards, dividers, snackbars, tooltips, progress.
/// Depth comes from surface steps and hairline borders; shadows only in light mode, and faint.
class PSurfaceThemes {
  PSurfaceThemes._();

  static BottomSheetThemeData bottomSheet(PColors p) => BottomSheetThemeData(
    showDragHandle: true,
    dragHandleColor: p.borderStrong,
    dragHandleSize: const Size(36, 4),
    backgroundColor: p.surface1,
    modalBackgroundColor: p.surface1,
    modalBarrierColor: p.scrim,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    modalElevation: 0,
    constraints: const BoxConstraints(minWidth: double.infinity),
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      side: BorderSide(color: p.border),
    ),
  );

  static DialogThemeData dialog(PColors p) => DialogThemeData(
    backgroundColor: p.surface1,
    surfaceTintColor: Colors.transparent,
    barrierColor: p.scrim,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(color: p.border),
    ),
    titleTextStyle: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: p.text,
      letterSpacing: -0.3,
    ),
    contentTextStyle: TextStyle(fontFamily: AppConstants.fontFamily, fontSize: 14, color: p.textMuted, height: 1.45),
  );

  static CardThemeData card(PColors p) => CardThemeData(
    color: p.surface1,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: PRadius.card,
      side: BorderSide(color: p.border),
    ),
  );

  static DividerThemeData divider(PColors p) => DividerThemeData(color: p.border, thickness: 1, space: 1);

  static ListTileThemeData listTile(PColors p) => ListTileThemeData(
    iconColor: p.textMuted,
    textColor: p.text,
    contentPadding: const EdgeInsets.symmetric(horizontal: PSpacing.lg),
    minVerticalPadding: PSpacing.md,
    subtitleTextStyle: TextStyle(fontFamily: AppConstants.fontFamily, fontSize: 13, color: p.textMuted),
  );

  static ProgressIndicatorThemeData progress(PColors p) => ProgressIndicatorThemeData(
    color: p.text,
    linearTrackColor: p.surface3,
    circularTrackColor: Colors.transparent,
    linearMinHeight: 4,
  );

  static TooltipThemeData tooltip(PColors p) => TooltipThemeData(
    decoration: BoxDecoration(color: p.inverse, borderRadius: BorderRadius.circular(PRadius.sm)),
    textStyle: TextStyle(fontFamily: AppConstants.fontFamily, fontSize: 12, color: p.onInverse),
  );

  static SnackBarThemeData snackBar(PColors p) => SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: p.surface2,
    elevation: 0,
    contentTextStyle: TextStyle(fontFamily: AppConstants.fontFamily, fontSize: 14, color: p.text),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: p.border),
    ),
  );
}
