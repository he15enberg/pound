import 'package:flutter/material.dart';

/// Custom tap feedback used everywhere instead of Material's default ripple
/// (plans/05-ui-polish-reference.md §1): fast scale-down on tap-down, a
/// springy `easeOutBack` overshoot back to 1.0 on release/cancel.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;

  const Pressable({super.key, required this.child, this.onTap, this.scaleDown = 0.965});

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _setDown(bool value) {
    if (mounted && _down != value) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _setDown(true) : null,
      onTapUp: enabled
          ? (_) {
              _setDown(false);
              widget.onTap!();
            }
          : null,
      onTapCancel: enabled ? () => _setDown(false) : null,
      child: AnimatedScale(
        scale: _down ? widget.scaleDown : 1.0,
        duration: Duration(milliseconds: _down ? 90 : 260),
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}
