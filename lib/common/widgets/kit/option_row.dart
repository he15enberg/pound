import 'package:flutter/material.dart';
import 'package:pound/common/widgets/motion/pressable.dart';
import 'package:pound/utils/theme/app_text_theme.dart';

/// Settings-style row: label (+ optional subtitle) on the left, an arbitrary
/// trailing widget on the right (plans/05 §4) — used throughout Profile
/// instead of `ListTile`.
class OptionRow extends StatelessWidget {
  final String label;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const OptionRow({super.key, required this.label, this.subtitle, this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: AppTextStyles.body(theme.colorScheme.onSurface).copyWith(fontSize: 13.5)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: AppTextStyles.caption(theme.hintColor).copyWith(fontSize: 11)),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
    return onTap == null ? row : Pressable(onTap: onTap, child: row);
  }
}
