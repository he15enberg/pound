import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';

/// Round icon button on a soft background.
class PCircularIconButton extends StatelessWidget {
  const PCircularIconButton({super.key, required this.icon, this.onPressed, this.size = 40, this.tooltip});

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Material(
      color: p.chip,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Tooltip(
          message: tooltip ?? '',
          child: SizedBox.square(
            dimension: size,
            child: Icon(icon, size: size * 0.48, color: p.textPrimary),
          ),
        ),
      ),
    );
  }
}
