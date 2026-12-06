import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../text/p_label.dart';

/// Labelled − value + control. Tap the value to type it (when [onTapValue] is set).
class PStepper extends StatelessWidget {
  const PStepper({
    super.key,
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
    this.onTapValue,
  });

  final String label;
  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final VoidCallback? onTapValue;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    Widget btn(IconData icon, VoidCallback? onTap) => InkResponse(
      onTap: onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onTap();
            },
      radius: 20,
      child: SizedBox(width: 30, height: 36, child: Icon(icon, size: 16, color: onTap == null ? p.textFaint : p.text)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PLabel(label),
        const SizedBox(height: 6),
        Container(
          height: 38,
          decoration: BoxDecoration(
            color: p.surface2,
            borderRadius: BorderRadius.circular(PRadius.sm),
            border: Border.all(color: p.border),
          ),
          child: Row(
            children: [
              btn(Iconsax.minus, onMinus),
              Expanded(
                child: GestureDetector(
                  onTap: onTapValue,
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: PMotion.fast,
                      transitionBuilder: (c, a) => FadeTransition(opacity: a, child: c),
                      child: Text(
                        value,
                        key: ValueKey(value),
                        style: PType.numM.copyWith(color: p.text, fontWeight: FontWeight.w600),
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
              ),
              btn(Iconsax.add, onPlus),
            ],
          ),
        ),
      ],
    );
  }
}
