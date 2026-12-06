import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';

/// The state of each part of the mark. [MarkPose.rest] is the logo as designed; the intro animates the rest.
///
/// Geometry (100 × 100 box, from pound-logo-kit.html): outer ring r 40 / stroke 2 / 28 %,
/// inner ring r 31 / stroke 2.6 / 55 %, plate r 20, centre dot r 6 in the accent colour.
@immutable
class MarkPose {
  const MarkPose({
    this.plateScale = 1,
    this.plateOpacity = 1,
    this.innerScale = 1,
    this.innerOpacity = 1,
    this.outerScale = 1,
    this.outerOpacity = 1,
    this.dotScale = 1,
    this.ripples = const [],
  });

  static const rest = MarkPose();

  final double plateScale;
  final double plateOpacity;
  final double innerScale;
  final double innerOpacity;
  final double outerScale;
  final double outerOpacity;
  final double dotScale;

  /// Expanding rings from the plate: scale (× plate radius), opacity, stroke width in logical px.
  final List<({double scale, double opacity, double width})> ripples;
}

/// The Pound mark: two rings, a plate and a green dot. Colours follow the theme (text + done) unless given.
class PoundMark extends StatelessWidget {
  const PoundMark({super.key, this.size = 64, this.pose = MarkPose.rest, this.color, this.accent});

  final double size;
  final MarkPose pose;
  final Color? color;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: PoundMarkPainter(pose: pose, color: color ?? p.text, accent: accent ?? p.done),
      ),
    );
  }
}

class PoundMarkPainter extends CustomPainter {
  PoundMarkPainter({required this.pose, required this.color, required this.accent});

  final MarkPose pose;
  final Color color;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.shortestSide / 100;
    final c = size.center(Offset.zero);

    void ring(double r, double w, double alpha, double scale, double opacity) {
      if (opacity <= 0 || scale <= 0) return;
      canvas.drawCircle(
        c,
        r * u * scale,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * u * scale
          ..color = color.withValues(alpha: alpha * opacity.clamp(0, 1)),
      );
    }

    for (final r in pose.ripples) {
      if (r.opacity <= 0) continue;
      canvas.drawCircle(
        c,
        20 * u * r.scale,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r.width
          ..color = color.withValues(alpha: r.opacity.clamp(0, 1)),
      );
    }
    ring(40, 2, 0.28, pose.outerScale, pose.outerOpacity);
    ring(31, 2.6, 0.55, pose.innerScale, pose.innerOpacity);
    if (pose.plateOpacity > 0) {
      canvas.drawCircle(
        c,
        20 * u * pose.plateScale,
        Paint()..color = color.withValues(alpha: pose.plateOpacity.clamp(0, 1)),
      );
    }
    if (pose.dotScale > 0 && pose.plateOpacity > 0) {
      canvas.drawCircle(
        c,
        6 * u * pose.dotScale,
        Paint()..color = accent.withValues(alpha: pose.plateOpacity.clamp(0, 1)),
      );
    }
  }

  @override
  bool shouldRepaint(PoundMarkPainter old) => old.pose != pose || old.color != color || old.accent != accent;
}
