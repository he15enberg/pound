import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/p_tokens.dart';

/// Full-width pill switch with a sliding thumb: [ Week | Routines ].
class PSegmentedTabs extends StatelessWidget {
  const PSegmentedTabs({super.key, required this.labels, required this.index, required this.onChanged});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    final n = labels.length;
    return Container(
      height: 42,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.surface1,
        borderRadius: BorderRadius.circular(PRadius.pill),
        border: Border.all(color: p.border),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: PMotion.normal,
            curve: PMotion.curve,
            alignment: Alignment(n == 1 ? 0 : -1 + index * 2 / (n - 1), 0),
            child: FractionallySizedBox(
              widthFactor: 1 / n,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(color: p.inverse, borderRadius: BorderRadius.circular(PRadius.pill)),
              ),
            ),
          ),
          Row(
            children: [
              for (final (i, label) in labels.indexed)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (i == index) return;
                      HapticFeedback.selectionClick();
                      onChanged(i);
                    },
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: PMotion.normal,
                        style: text.labelLarge!.copyWith(color: i == index ? p.onInverse : p.textMuted),
                        child: Text(label),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
