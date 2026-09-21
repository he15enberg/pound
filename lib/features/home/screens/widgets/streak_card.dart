import 'package:flutter/material.dart';
import 'package:pound/utils/theme/app_colors.dart';
import 'package:pound/utils/theme/app_text_theme.dart';

class StreakCard extends StatelessWidget {
  final int days;

  const StreakCard({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = theme.colorScheme.onSurface;
    final mutedFg = theme.hintColor;
    final filled = days.clamp(0, 7);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CURRENT STREAK', style: AppTextStyles.label(mutedFg)),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$days', style: AppTextStyles.display(fg)),
              const SizedBox(width: 6),
              Text('days', style: AppTextStyles.body(mutedFg)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(7, (i) {
              final on = i < filled;
              // Reuses the muscle-activation "primary" red purely for visual
              // energy here (matches ui-concepts.html) — not a muscle
              // indicator, just borrowing the same vivid accent.
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: i == 6 ? 0 : 4),
                  decoration: BoxDecoration(
                    color: on ? MuscleColors.of(context).primary : theme.dividerColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
