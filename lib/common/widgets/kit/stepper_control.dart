import 'package:flutter/material.dart';
import 'package:pound/common/widgets/motion/pressable.dart';
import 'package:pound/utils/theme/app_colors.dart';
import 'package:pound/utils/theme/app_text_theme.dart';

/// Pill-shaped +/- numeric stepper (plans/05 §4) — used for the weekly goal,
/// rest-timer default, and (in a later pass) set-logging weight/reps instead
/// of a bare `TextFormField`.
class StepperControl extends StatelessWidget {
  final String label;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  const StepperControl({super.key, required this.label, this.onDecrement, this.onIncrement});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.brightness == Brightness.dark ? AppColors.darkMuted : AppColors.lightMuted;
    final secondary = theme.brightness == Brightness.dark ? AppColors.darkSecondary : AppColors.lightSecondary;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: muted, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _stepButton(context, '–', secondary, onDecrement),
          SizedBox(
            width: 48,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.numeric(AppTextStyles.label(theme.colorScheme.onSurface)).copyWith(fontSize: 13),
            ),
          ),
          _stepButton(context, '+', secondary, onIncrement),
        ],
      ),
    );
  }

  Widget _stepButton(BuildContext context, String symbol, Color bg, VoidCallback? onTap) {
    final theme = Theme.of(context);
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: onTap == null ? bg.withValues(alpha: 0.5) : bg,
          shape: BoxShape.circle,
        ),
        child: Text(symbol, style: AppTextStyles.h3(theme.colorScheme.onSurface).copyWith(fontSize: 16, height: 1)),
      ),
    );
  }
}
