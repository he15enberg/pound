import 'dart:math' as math;
import 'dart:ui' show Offset, lerpDouble;

import 'package:flutter/animation.dart';

import '../../../common/widgets/brand/pound_mark.dart';

/// The "Slam zoom → app" intro from pound-logo-kit.html, as pure functions of time (ms).
///
/// Every row of the kit's timeline is one call to [_seg] with the same start, duration and curve,
/// so the two can be compared line by line.
abstract final class IntroTimeline {
  /// Total length, in kit time.
  static const totalMs = 1620;

  /// Played this much slower than the kit (kit ms × slowdown = real ms).
  static const slowdown = 1.35;

  /// If start-up isn't finished by here (just before the blast), the intro holds on the logo.
  static const holdMs = 720;

  /// Haptic moments.
  static const slamMs = 290;
  static const blastMs = 900;

  // Curves from the kit (cubic-bezier equivalents).
  static const slam = Cubic(0.7, 0.0, 1.0, 0.6);
  static const out = Cubic(0.2, 0.7, 0.2, 1.0);
  static const back = Cubic(0.34, 1.56, 0.64, 1.0);
  static const ripple = Cubic(0.1, 0.6, 0.3, 1.0);
  static const revealCurve = Cubic(0.7, 0.0, 0.3, 1.0);

  /// Progress 0…1 of a segment at time [t], clamped, with [curve] applied.
  static double _seg(double t, int start, int duration, [Curve curve = Curves.linear]) =>
      curve.transform(((t - start) / duration).clamp(0.0, 1.0));

  /// Linear interpolation through (offset, value) stops. Offsets must be ascending, 0 … 1.
  static double keys(double p, List<(double, double)> stops) {
    if (p <= stops.first.$1) return stops.first.$2;
    for (var i = 1; i < stops.length; i++) {
      final (o1, v1) = stops[i];
      if (p <= o1) {
        final (o0, v0) = stops[i - 1];
        return lerpDouble(v0, v1, (p - o0) / (o1 - o0))!;
      }
    }
    return stops.last.$2;
  }

  /// Shake offset: 5 evenly spaced keyframes of amplitude [a] px, back to zero.
  static Offset _shake(double p, double a) {
    if (p <= 0 || p >= 1) return Offset.zero;
    final xs = [0.0, -a, a, -a * .5, 0.0], ys = [0.0, a, -a * .6, a * .3, 0.0];
    final stops = [0.0, .25, .5, .75, 1.0];
    return Offset(
      keys(p, [for (var i = 0; i < 5; i++) (stops[i], xs[i])]),
      keys(p, [for (var i = 0; i < 5; i++) (stops[i], ys[i])]),
    );
  }

  // ---- SLAM ----

  /// Plate 9× → 0.86 (slam) → 1.04 (ease-out) → 1, fading in during the fall; then the anticipation pulse.
  static (double scale, double opacity) plate(double t) {
    final p = _seg(t, 0, 470);
    double scale;
    if (p < .62) {
      scale = lerpDouble(9, .86, slam.transform(p / .62))!;
    } else if (p < .82) {
      scale = lerpDouble(.86, 1.04, Curves.easeOut.transform((p - .62) / .2))!;
    } else {
      scale = lerpDouble(1.04, 1, (p - .82) / .18)!;
    }
    final opacity = p >= .62 ? 1.0 : slam.transform(p / .62);
    // Blast: pull in 0.9×, push 1.12× (added on top; returns to 1 after).
    final pulse = t >= 740 && t <= 1000
        ? keys(Curves.easeInOut.transform(_seg(t, 740, 260)), [(0, 1), (.35, .9), (1, 1.12)])
        : 1.0;
    return (scale * pulse, opacity);
  }

  static double flash(double t) =>
      keys(_seg(t, 280, 220), [(0, 0), (.5, .14), (1, 0)]) + keys(_seg(t, 900, 240), [(0, 0), (.5, .10), (1, 0)]);

  static Offset shake(double t) => _shake(_seg(t, 290, 300), 5) + _shake(_seg(t, 900, 220), 2);

  /// Ripple 1 → 3× @ 80 %, ripple 2 → 2.4× @ 50 %.
  static List<({double scale, double opacity, double width})> ripples(double t) {
    final r = <({double scale, double opacity, double width})>[];
    if (t >= 290 && t <= 890) {
      final p = _seg(t, 290, 600, ripple);
      r.add((scale: lerpDouble(1, 3, p)!, opacity: lerpDouble(.8, 0, p)!, width: 3));
    }
    if (t >= 340 && t <= 890) {
      final p = _seg(t, 340, 550, ripple);
      r.add((scale: lerpDouble(1, 2.4, p)!, opacity: lerpDouble(.5, 0, p)!, width: 2));
    }
    return r;
  }

  static (double scale, double opacity) innerRing(double t) {
    final p = _seg(t, 310, 480, back);
    return (lerpDouble(.4, 1, p)!, p.clamp(0, 1));
  }

  static (double scale, double opacity) outerRing(double t) {
    final p = _seg(t, 370, 480, back);
    return (lerpDouble(.4, 1, p)!, p.clamp(0, 1));
  }

  /// Dot 0 → 1.45 → 1.
  static double dot(double t) => keys(_seg(t, 470, 380, out), [(0, 0), (.6, 1.45), (1, 1)]);

  /// Wordmark: opacity, y offset (px), letter spacing (em).
  static (double opacity, double dy, double trackingEm) word(double t) {
    final p = _seg(t, 540, 520, out);
    return (p, lerpDouble(10, 0, p)!, lerpDouble(.12, -.04, p)!);
  }

  // ---- BLAST → APP ----

  /// Logo stage fades out and grows 1 → 1.35.
  static (double scale, double opacity) stage(double t) {
    final p = _seg(t, 980, 360, Curves.easeIn);
    return (lerpDouble(1, 1.35, p)!, 1 - p);
  }

  /// Reveal circle radius as a fraction 0 … 1 of the distance to the farthest corner.
  static double reveal(double t) => _seg(t, 900, 560, revealCurve);

  /// Ring on the reveal edge: opacity (fades in fast, then out as it grows).
  static double edgeOpacity(double t) => t < 900 ? 0 : keys(_seg(t, 900, 620, revealCurve), [(0, 0), (.08, 1), (1, 0)]);

  /// Overlay is gone after this.
  static bool done(double t) => t >= 1520;

  static MarkPose markPose(double t) {
    final (ps, po) = plate(t);
    final (is_, io) = innerRing(t);
    final (os, oo) = outerRing(t);
    return MarkPose(
      plateScale: ps,
      plateOpacity: po,
      innerScale: is_,
      innerOpacity: io,
      outerScale: os,
      outerOpacity: oo,
      dotScale: dot(t),
      ripples: ripples(t),
    );
  }

  /// Farthest-corner distance from [center] in a [w] × [h] box.
  static double maxRadius(double w, double h, Offset center) =>
      [Offset.zero, Offset(w, 0), Offset(0, h), Offset(w, h)].map((c) => (c - center).distance).reduce(math.max);
}
