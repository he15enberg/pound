import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/p_tokens.dart';

/// Horizontal single-choice chip row with an "All" option (null).
class PFilterChips<T> extends StatelessWidget {
  const PFilterChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.allLabel = 'All',
  });

  final Map<T, String> options;
  final T? selected;
  final ValueChanged<T?> onSelected;
  final String allLabel;

  @override
  Widget build(BuildContext context) {
    final entries = <(T?, String)>[(null, allLabel), for (final e in options.entries) (e.key, e.value)];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: PSpacing.page),
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final (value, label) = entries[i];
          final on = value == selected;
          return ChoiceChip(
            label: Text(label),
            selected: on,
            visualDensity: VisualDensity.compact,
            onSelected: (_) {
              HapticFeedback.selectionClick();
              onSelected(on ? null : value);
            },
          );
        },
      ),
    );
  }
}
