import 'package:flutter/material.dart';

import '../../core/theme/p_tokens.dart';

/// Thin rounded progress bar (rest timer, weekly goal). Animates between values.
class PProgressBar extends StatelessWidget {
  const PProgressBar({super.key, required this.value, this.color, this.trackColor, this.height = 4});

  /// 0 … 1.
  final double value;

  /// Defaults to the text colour.
  final Color? color;
  final Color? trackColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: trackColor ?? p.surface3),
            TweenAnimationBuilder<double>(
              tween: Tween(end: value.clamp(0, 1)),
              duration: PMotion.normal,
              curve: PMotion.curve,
              builder: (_, v, _) => FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: v,
                child: ColoredBox(color: color ?? p.text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
