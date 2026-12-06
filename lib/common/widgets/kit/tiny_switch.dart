import 'package:flutter/material.dart';
import 'package:pound/common/widgets/motion/pressable.dart';
import 'package:pound/utils/theme/app_colors.dart';

/// Custom toggle switch (plans/05 §4) used instead of Material's `Switch`.
class TinySwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const TinySwitch({super.key, required this.value, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.brightness == Brightness.dark ? AppColors.darkMuted : AppColors.lightMuted;
    final brand = theme.colorScheme.primary;

    return Pressable(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 40,
        height: 24,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? brand.withValues(alpha: 0.35) : muted,
          borderRadius: BorderRadius.circular(999),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? brand : theme.hintColor,
            ),
          ),
        ),
      ),
    );
  }
}
