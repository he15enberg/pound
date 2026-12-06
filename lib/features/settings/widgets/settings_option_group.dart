import 'package:flutter/material.dart';

import '../../../common/widgets/text/p_label.dart';
import '../../../core/theme/p_tokens.dart';

/// A labelled segmented choice, e.g. THEME: System / Light / Dark.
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PLabel(label),
        const SizedBox(height: PSpacing.sm),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<T>(
            showSelectedIcon: false,
            segments: [for (final e in options.entries) ButtonSegment(value: e.key, label: Text(e.value))],
            selected: {selected},
            onSelectionChanged: (v) => onSelected(v.first),
          ),
        ),
      ],
    );
  }
}
