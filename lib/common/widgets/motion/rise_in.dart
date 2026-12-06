import 'package:flutter/material.dart';

/// Staggered entrance animation (plans/05-ui-polish-reference.md §3) — fade +
/// slide-up on first build, respects the OS reduce-motion setting. Use
/// [riseList] to apply increasing delay per item (capped at 7) to a list of
/// children, e.g. the children of a [Column] or [ListView].
class RiseIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;

  const RiseIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 420),
  });

  @override
  State<RiseIn> createState() => _RiseInState();
}

class _RiseInState extends State<RiseIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: widget.duration);
  late final Animation<double> _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
  late final Animation<Offset> _slide =
      Tween(begin: const Offset(0, 0.08), end: Offset.zero).animate(_fade);

  bool get _reduceMotion => WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;

  @override
  void initState() {
    super.initState();
    if (_reduceMotion) {
      _controller.value = 1;
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Wraps each child in [RiseIn] with a stagger delay, capped at [cap] items
/// so a long list doesn't take forever to finish animating in.
List<Widget> riseList(
  List<Widget> children, {
  Duration step = const Duration(milliseconds: 70),
  int cap = 7,
}) {
  return [
    for (var i = 0; i < children.length; i++)
      RiseIn(delay: step * (i < cap ? i : cap), child: children[i]),
  ];
}
