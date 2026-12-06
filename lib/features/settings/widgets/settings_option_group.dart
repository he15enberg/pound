import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';

/// A labelled row of choices (segmented), e.g. Theme: System / Light / Dark.
class SettingsOptionGroup<T> extends StatelessWidget {
  const SettingsOptionGroup({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: PSpacing.sm),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<T>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: p.primarySoft,
              selectedForegroundColor: p.primary,
              side: BorderSide(color: p.border),
            ),
            segments: [for (final e in options.entries) ButtonSegment(value: e.key, label: Text(e.value))],
            selected: {selected},
            onSelectionChanged: (v) => onSelected(v.first),
          ),
        ),
      ],
    );
  }
}
