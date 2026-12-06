import 'package:flutter/material.dart';

import '../../core/theme/p_tokens.dart';
import '../../core/theme/p_type.dart';
import '../../utils/formatters/formatters.dart';

enum PDayState {
  /// Workout done.
  done,

  /// Routine planned, not done yet (future).
  planned,

  /// Rest day.
  rest,

  /// Planned but missed (past).
  missed,
}

/// Mon–Sun row of day boxes for the weekly plan. Today is filled with the inverse colour.
class PWeekStrip extends StatelessWidget {
  const PWeekStrip({super.key, required this.days, required this.today, this.dates, this.onTap});

  /// Seven states, Monday first.
  final List<PDayState> days;

  /// 1 (Mon) … 7 (Sun).
  final int today;

  /// Day-of-month numbers shown in the boxes (defaults to 1…7).
  final List<int>? dates;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    assert(days.length == 7);
    return Row(
      children: [
        for (var i = 0; i < 7; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: _Day(
              weekday: i + 1,
              state: days[i],
              isToday: today == i + 1,
              date: dates?[i] ?? i + 1,
              onTap: onTap == null ? null : () => onTap!(i + 1),
            ),
          ),
        ],
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.weekday, required this.state, required this.isToday, required this.date, this.onTap});

  final int weekday;
  final PDayState state;
  final bool isToday;
  final int date;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final (bg, fg, border) = isToday
        ? (p.inverse, p.onInverse, p.inverse)
        : switch (state) {
            PDayState.done => (p.surface3, p.text, p.surface3),
            PDayState.planned => (Colors.transparent, p.text, p.text),
            PDayState.rest => (Colors.transparent, p.textFaint, p.border),
            PDayState.missed => (Colors.transparent, p.danger, p.danger),
          };
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Text(Formatters.weekdayShort(weekday)[0], style: PType.label.copyWith(color: isToday ? p.text : p.textMuted)),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: PMotion.normal,
            width: double.infinity,
            height: 44,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(PRadius.md),
              border: Border.all(color: border),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '$date',
                  style: PType.numM.copyWith(color: fg, fontSize: 13, fontWeight: FontWeight.w600),
                ),
                if (state == PDayState.done)
                  Positioned(
                    bottom: 5,
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(color: p.done, shape: BoxShape.circle),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
