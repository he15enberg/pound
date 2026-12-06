import 'package:flutter/material.dart';

/// Odometer-style rolling digit animation (plans/05-ui-polish-reference.md
/// §2) — each digit is a 0-9 column clipped to one line height, slid into
/// place with [AnimatedSlide]. Non-digit characters (units, %, separators)
/// render as plain text. First appearance rolls up from an all-zero string
/// unless [animateFromZero] is false.
class RollingNumber extends StatefulWidget {
  final String text;
  final TextStyle style;
  final Duration duration;
  final bool animateFromZero;

  const RollingNumber({
    super.key,
    required this.text,
    required this.style,
    this.duration = const Duration(milliseconds: 650),
    this.animateFromZero = true,
  });

  @override
  State<RollingNumber> createState() => _RollingNumberState();
}

class _RollingNumberState extends State<RollingNumber> {
  late String _display;

  static final _digitPattern = RegExp(r'[0-9]');

  @override
  void initState() {
    super.initState();
    _display = widget.animateFromZero ? _zeroed(widget.text) : widget.text;
    if (widget.animateFromZero) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _display = widget.text);
      });
    }
  }

  @override
  void didUpdateWidget(covariant RollingNumber old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) {
      setState(() => _display = widget.text);
    }
  }

  String _zeroed(String text) => text.replaceAllMapped(_digitPattern, (_) => '0');

  @override
  Widget build(BuildContext context) {
    final target = widget.text;
    var disp = _display;
    if (disp.length < target.length) {
      disp = disp.padLeft(target.length, '0');
    } else if (disp.length > target.length) {
      disp = disp.substring(disp.length - target.length);
    }

    final painter = TextPainter(
      text: TextSpan(text: '0', style: widget.style),
      textDirection: TextDirection.ltr,
    )..layout();
    final digitHeight = painter.height;

    final chars = target.split('');
    final dispChars = disp.split('');

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: List.generate(chars.length, (i) {
        final ch = chars[i];
        if (_digitPattern.hasMatch(ch)) {
          final digit = int.tryParse(dispChars[i]) ?? 0;
          return _DigitColumn(digit: digit, height: digitHeight, duration: widget.duration, style: widget.style);
        }
        return Text(ch, style: widget.style);
      }),
    );
  }
}

class _DigitColumn extends StatelessWidget {
  final int digit;
  final double height;
  final Duration duration;
  final TextStyle style;

  const _DigitColumn({required this.digit, required this.height, required this.duration, required this.style});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SizedBox(
        height: height,
        child: AnimatedSlide(
          offset: Offset(0, -digit / 10),
          duration: duration,
          curve: Curves.easeOutCubic,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              10,
              (d) => SizedBox(
                height: height,
                child: Center(child: Text('$d', style: style)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
