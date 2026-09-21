import 'package:flutter/material.dart';
import 'package:pound/utils/constants/muscles.dart';
import 'package:pound/utils/theme/app_colors.dart';
import 'package:pound/utils/theme/app_text_theme.dart';

/// A small colored-dot + label tag for a muscle, colored by whether it's the
/// primary or secondary target — the same visual language as the 2D/3D
/// visualizer and web/ui-concepts.html, kept consistent across the app.
class MuscleChip extends StatelessWidget {
  final MuscleId muscle;
  final bool isPrimary;

  const MuscleChip({super.key, required this.muscle, required this.isPrimary});

  @override
  Widget build(BuildContext context) {
    final colors = MuscleColors.of(context);
    final color = isPrimary ? colors.primary : colors.secondary;
    final mutedFg = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkMutedForeground
        : AppColors.lightMutedForeground;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          margin: const EdgeInsets.only(right: 5),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        Text(muscle.label, style: AppTextStyles.caption(mutedFg)),
      ],
    );
  }
}
