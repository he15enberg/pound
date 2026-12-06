import 'package:flutter/material.dart';
import 'package:pound/common/widgets/motion/pressable.dart';
import 'package:pound/utils/theme/app_colors.dart';
import 'package:pound/utils/theme/app_text_theme.dart';

/// Full-pill (100px radius) button used for every primary/ghost action
/// instead of Material's `ElevatedButton`/`OutlinedButton` (plans/05 §4),
/// wrapped in [Pressable] for the custom press feedback instead of a ripple.
class PillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Widget? icon;
  final bool ghost;
  final bool expand;

  const PillButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.ghost = false,
    this.expand = true,
  });

  const PillButton.ghost({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.expand = true,
  }) : ghost = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final disabled = onTap == null;
    final bg = ghost ? theme.cardTheme.color ?? AppColors.darkMuted : theme.colorScheme.primary;
    final fg = ghost ? theme.colorScheme.onSurface : Colors.white;

    final content = Container(
      width: expand ? double.infinity : null,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      decoration: BoxDecoration(
        color: disabled ? bg.withValues(alpha: 0.4) : bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[icon!, const SizedBox(width: 8)],
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.label(disabled ? fg.withValues(alpha: 0.6) : fg).copyWith(fontSize: 14),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    return Pressable(onTap: onTap, child: content);
  }
}
