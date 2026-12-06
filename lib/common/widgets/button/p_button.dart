import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';
import '../../../utils/constants/constants.dart';

enum PButtonKind {
  /// Solid inverse pill (white on dark, black on light). One per screen.
  primary,

  /// Outlined pill.
  secondary,

  /// Text only.
  ghost,

  /// Red outline, for delete/discard.
  danger,

  /// Solid red, for the confirm button of a destructive question.
  dangerSolid,
}

/// App button. Styles come from the theme; this picks the kind and handles icon + full width.
class PButton extends StatelessWidget {
  const PButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.kind = PButtonKind.primary,
    this.expand = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PButtonKind kind;

  /// Take the full width.
  final bool expand;

  /// 36 px tall instead of 48 (header actions like "Finish").
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final size = Size(expand ? double.infinity : 0, compact ? 36 : 48);
    final pad = EdgeInsets.symmetric(horizontal: compact ? 14 : 20);
    // a widget-level textStyle replaces the theme's, so the font family must be set here too
    final text = TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: compact ? 13 : 15,
      fontWeight: FontWeight.w600,
    );
    final child = icon == null
        ? Text(label)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: compact ? 16 : 18),
              const SizedBox(width: PSpacing.sm),
              Text(label),
            ],
          );
    return switch (kind) {
      PButtonKind.primary => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(minimumSize: size, padding: pad, textStyle: text),
        child: child,
      ),
      PButtonKind.secondary => OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(minimumSize: size, padding: pad, textStyle: text),
        child: child,
      ),
      PButtonKind.ghost => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(minimumSize: size, padding: pad, textStyle: text),
        child: child,
      ),
      PButtonKind.dangerSolid => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: size,
          padding: pad,
          textStyle: text,
          backgroundColor: p.danger,
          foregroundColor: Colors.white,
        ),
        child: child,
      ),
      PButtonKind.danger => OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: size,
          padding: pad,
          textStyle: text,
          foregroundColor: p.danger,
          side: BorderSide(color: p.danger.withValues(alpha: 0.5)),
        ),
        child: child,
      ),
    };
  }
}
