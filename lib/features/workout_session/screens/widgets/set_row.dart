import 'package:flutter/material.dart';
import 'package:pound/data/local/models/set_entry.dart';

class SetRow extends StatelessWidget {
  final SetEntry entry;
  final ValueChanged<double> onWeightChanged;
  final ValueChanged<int> onRepsChanged;
  final VoidCallback onToggleComplete;

  const SetRow({
    super.key,
    required this.entry,
    required this.onWeightChanged,
    required this.onRepsChanged,
    required this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: entry.completed ? theme.primaryColor.withValues(alpha: 0.1) : null,
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          SizedBox(width: 28, child: Text('${entry.setIndex + 1}', style: theme.textTheme.bodySmall)),
          Expanded(
            child: _NumberField(
              initialValue: entry.weightKg == 0 ? '' : _trimZero(entry.weightKg),
              onChanged: (v) => onWeightChanged(double.tryParse(v) ?? 0),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _NumberField(
              initialValue: entry.reps == 0 ? '' : '${entry.reps}',
              onChanged: (v) => onRepsChanged(int.tryParse(v) ?? 0),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: onToggleComplete,
            icon: Icon(
              entry.completed ? Icons.check_circle : Icons.check_circle_outline,
              color: entry.completed ? theme.primaryColor : theme.hintColor,
            ),
          ),
        ],
      ),
    );
  }

  static String _trimZero(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';
}

class _NumberField extends StatelessWidget {
  final String initialValue;
  final ValueChanged<String> onChanged;

  const _NumberField({required this.initialValue, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialValue,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textAlign: TextAlign.center,
      onChanged: onChanged,
      decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 10)),
    );
  }
}
