import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/button/p_button.dart';
import '../../../common/widgets/text/p_label.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../utils/formatters/formatters.dart';

/// Result of [RestPickerSheet].
typedef RestChoice = ({int seconds, bool forAll});

/// Choose rest between sets, for this exercise or every exercise in the routine.
class RestPickerSheet extends StatefulWidget {
  const RestPickerSheet({super.key, required this.current});

  final int current;

  static const options = [30, 45, 60, 75, 90, 120, 150, 180, 240, 300];

  @override
  State<RestPickerSheet> createState() => _RestPickerSheetState();
}

class _RestPickerSheetState extends State<RestPickerSheet> {
  late int _value = widget.current;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(PSpacing.page, 0, PSpacing.page, PSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PLabel('Rest between sets'),
            const SizedBox(height: PSpacing.md),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in RestPickerSheet.options)
                  ChoiceChip(
                    label: Text(Formatters.rest(s)),
                    selected: s == _value,
                    onSelected: (_) => setState(() => _value = s),
                  ),
              ],
            ),
            const SizedBox(height: PSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: PButton(
                    label: 'All exercises',
                    kind: PButtonKind.secondary,
                    onPressed: () => Get.back(result: (seconds: _value, forAll: true)),
                  ),
                ),
                const SizedBox(width: PSpacing.sm),
                Expanded(
                  child: PButton(
                    label: 'This exercise',
                    onPressed: () => Get.back(result: (seconds: _value, forAll: false)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
