import 'package:flutter/material.dart';
import 'package:pound/common/widgets/motion/pressable.dart';
import 'package:pound/utils/theme/app_colors.dart';
import 'package:pound/utils/theme/app_text_theme.dart';

/// Pill-shaped segmented control (plans/05 §4) used in place of a row of
/// `ChoiceChip`s or a `CupertinoSegmentedControl`.
class SegmentedControl<T> extends StatelessWidget {
  final List<T> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final String Function(T) labelBuilder;

  const SegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.labelBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark ? AppColors.darkMuted : AppColors.lightMuted,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: Pressable(
                onTap: () => onChanged(option),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: option == selected ? theme.cardTheme.color : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    labelBuilder(option),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.label(
                      option == selected ? theme.colorScheme.onSurface : theme.hintColor,
                    ).copyWith(fontSize: 11),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
