import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../common/widgets/brand/pound_lockup.dart';
import '../../../common/widgets/brand/pound_mark.dart';
import '../../../core/theme/p_tokens.dart';
import '../models/intro_timeline.dart';

/// Plays the intro over [child] once per cold start, then gets out of the way.
///
/// The real app is built underneath from the first frame and revealed through a growing circle,
/// so there's no route change and no jump. Tap to skip. With "remove animations" on, the mark just fades.
class IntroGate extends StatefulWidget {
  const IntroGate({super.key, required this.child, this.ready});

  final Widget child;

  /// The app is revealed only after this completes; until then the intro holds on the logo.
  final Future<void>? ready;

  /// Set once the intro has run in this process (hot restart / theme rebuilds don't replay it).
  static bool _played = false;

  /// For tests.
  @visibleForTesting
  static void reset() => _played = false;

  @override
  State<IntroGate> createState() => _IntroGateState();
}

class _IntroGateState extends State<IntroGate> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  bool _showing = !IntroGate._played;
  bool _started = false;
  bool _reduced = false;
  bool _isReady = false;
  bool _held = false;
  bool _skipWhenReady = false;
  final _haptics = <int>{};

  @override
  void initState() {
    super.initState();
    _c =
        AnimationController(
            vsync: this,
            duration: Duration(milliseconds: (IntroTimeline.totalMs * IntroTimeline.slowdown).round()),
          )
          ..addListener(_tick)
          ..addStatusListener((s) {
            if (s == AnimationStatus.completed && _isReady) _finish();
          });
    final ready = widget.ready;
    if (ready == null) {
      _isReady = true;
    } else {
      ready.whenComplete(_onReady);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_showing || _started) return;
    _started = true;
    IntroGate._played = true;
    _reduced = MediaQuery.disableAnimationsOf(context);
    if (_reduced) _c.duration = const Duration(milliseconds: 900);
    _c.forward();
  }

  void _onReady() {
    if (!mounted) return;
    _isReady = true;
    if (_skipWhenReady) return _finish();
    if (_held) {
      _held = false;
      _c.forward();
    }
  }

  void _tick() {
    final t = _c.value * IntroTimeline.totalMs;
    // Hold on the logo until start-up work is done.
    final holdAt = _reduced ? IntroTimeline.totalMs / 2 : IntroTimeline.holdMs;
    if (!_isReady && !_held && t >= holdAt) {
      // Setting the value stops the controller, even if a long frame already carried it past the hold.
      _held = true;
      _c.value = holdAt / IntroTimeline.totalMs;
      return;
    }
    if (_reduced) return;
    if (t >= IntroTimeline.slamMs && _haptics.add(IntroTimeline.slamMs)) HapticFeedback.heavyImpact();
    if (t >= IntroTimeline.blastMs && _haptics.add(IntroTimeline.blastMs)) HapticFeedback.lightImpact();
    if (IntroTimeline.done(t)) _finish();
  }

  /// Tap: finish now, or as soon as start-up is done.
  void _skip() => _isReady ? _finish() : _skipWhenReady = true;

  void _finish() {
    if (!_showing || !mounted) return;
    setState(() => _showing = false);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_showing) return widget.child;
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          // the overlay sits beside the app's Scaffold, so give its text a Material ancestor
          child: Material(
            type: MaterialType.transparency,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _skip,
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) =>
                    _reduced ? _ReducedIntro(progress: _c.value) : _Intro(t: _c.value * IntroTimeline.totalMs),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Where the mark sits: horizontally centred, 41 % down (the reveal starts here).
const _markCenterY = 0.41;

class _Intro extends StatelessWidget {
  const _Intro({required this.t});

  final double t;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth, h = box.maxHeight;
        final markSize = (w * 0.4).clamp(120.0, 180.0);
        final center = Offset(w / 2, h * _markCenterY);
        final revealR = IntroTimeline.reveal(t) * IntroTimeline.maxRadius(w, h, center);
        final (stageScale, stageOpacity) = IntroTimeline.stage(t);
        final (wordOpacity, wordDy, tracking) = IntroTimeline.word(t);
        final wordSize = markSize * 0.25;
        final flash = IntroTimeline.flash(t);
        final edge = IntroTimeline.edgeOpacity(t);

        return Stack(
          children: [
            // background with a growing hole that shows the app underneath
            Positioned.fill(
              child: ClipPath(
                clipper: _HoleClipper(center: center, radius: revealR),
                child: ColoredBox(
                  color: p.bg,
                  child: Stack(
                    children: [
                      Transform.translate(
                        offset: IntroTimeline.shake(t),
                        child: Opacity(
                          opacity: stageOpacity.clamp(0, 1),
                          child: Stack(
                            children: [
                              Positioned(
                                left: center.dx - markSize / 2,
                                top: center.dy - markSize / 2,
                                child: Transform.scale(
                                  scale: stageScale,
                                  child: PoundMark(size: markSize, pose: IntroTimeline.markPose(t)),
                                ),
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                top: center.dy + markSize / 2 + 14 + wordDy,
                                child: Opacity(
                                  opacity: wordOpacity.clamp(0, 1),
                                  child: Text(
                                    'pound',
                                    textAlign: TextAlign.center,
                                    style: PoundLockup.wordStyle(
                                      context,
                                      wordSize,
                                    ).copyWith(letterSpacing: tracking * wordSize),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // the ring on the reveal edge
            if (edge > 0 && revealR > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _EdgePainter(
                      center: center,
                      radius: revealR,
                      color: p.text.withValues(alpha: edge),
                    ),
                  ),
                ),
              ),
            if (flash > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(color: p.text.withValues(alpha: flash.clamp(0, 1))),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// "Remove animations" on: the mark fades in, then the overlay fades out.
class _ReducedIntro extends StatelessWidget {
  const _ReducedIntro({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final markIn = (progress / .4).clamp(0.0, 1.0);
    final out = ((progress - .6) / .4).clamp(0.0, 1.0);
    return Opacity(
      opacity: 1 - out,
      child: ColoredBox(
        color: p.bg,
        child: Align(
          alignment: const Alignment(0, _markCenterY * 2 - 1),
          child: Opacity(opacity: markIn, child: const PoundMark(size: 140)),
        ),
      ),
    );
  }
}

class _HoleClipper extends CustomClipper<Path> {
  _HoleClipper({required this.center, required this.radius});

  final Offset center;
  final double radius;

  @override
  Path getClip(Size size) {
    final full = Path()..addRect(Offset.zero & size);
    if (radius <= 0) return full;
    return Path.combine(
      PathOperation.difference,
      full,
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldReclip(_HoleClipper old) => old.radius != radius || old.center != center;
}

class _EdgePainter extends CustomPainter {
  _EdgePainter({required this.center, required this.radius, required this.color});

  final Offset center;
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_EdgePainter old) => old.radius != radius || old.color != color;
}
