import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';

/// Rounded action button. [filled] uses the primary colour; otherwise a soft chip look.
class PPillButton extends StatelessWidget {
  const PPillButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.filled = true,
    this.expand = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool filled;

  /// Take the full width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final style = FilledButton.styleFrom(
      backgroundColor: filled ? p.primary : p.chip,
      foregroundColor: filled ? p.onPrimary : p.textPrimary,
      minimumSize: Size(expand ? double.infinity : 0, 48),
    );
    return icon == null
        ? FilledButton(onPressed: onPressed, style: style, child: Text(label))
        : FilledButton.icon(onPressed: onPressed, style: style, icon: Icon(icon, size: 18), label: Text(label));
  }
}
