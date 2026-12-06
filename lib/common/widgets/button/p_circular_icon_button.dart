import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';

/// Round icon button with a hairline border.
class PCircularIconButton extends StatelessWidget {
  const PCircularIconButton({super.key, required this.icon, this.onPressed, this.size = 36, this.tooltip});

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final button = Material(
      color: p.surface1,
      shape: CircleBorder(side: BorderSide(color: p.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox.square(
          dimension: size,
          child: Icon(icon, size: size * 0.5, color: p.text),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}
