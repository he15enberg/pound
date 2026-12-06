import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/button/p_button.dart';
import '../../../common/widgets/p_stat_tile.dart';
import '../../../common/widgets/text/p_label.dart';
import '../../../common/widgets/text/p_tag.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../../../data/models/weight_unit.dart';
import '../../../data/models/workout.dart';
import '../../../utils/formatters/formatters.dart';

/// Shown after finishing: time, volume, sets and any personal records.
class WorkoutSummarySheet extends StatelessWidget {
  const WorkoutSummarySheet({super.key, required this.summary, required this.unit});

  final WorkoutSummary summary;
  final WeightUnit unit;

  String _recordValue(PersonalRecord r) => switch (r.type) {
    PrType.reps => '${r.reps} reps',
    PrType.weight => Formatters.weight(r.value, unit),
    PrType.oneRepMax => '${Formatters.weight(r.value, unit)} est.',
    PrType.volume => '${Formatters.weight(r.weightKg, unit, withUnit: false)} × ${r.reps}',
  };

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    final s = summary;
    final time = Formatters.durationParts(s.duration);
    final volume = Formatters.volumeParts(s.volumeKg, unit);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(PSpacing.page, PSpacing.sm, PSpacing.page, PSpacing.lg),
          children: [
            Center(
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: p.done, shape: BoxShape.circle),
                child: Icon(Icons.check_rounded, color: p.onDone, size: 30),
              ),
            ),
            const SizedBox(height: PSpacing.lg),
            const Center(child: PLabel('Workout complete')),
            const SizedBox(height: PSpacing.xs),
            Center(
              child: Text(s.name, style: text.headlineMedium, textAlign: TextAlign.center),
            ),
            const SizedBox(height: PSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: PStatTile(label: 'Time', value: time.$1, unit: time.$2),
                ),
                const SizedBox(width: PSpacing.sm),
                Expanded(
                  child: PStatTile(label: 'Volume', value: volume.$1, unit: volume.$2),
                ),
                const SizedBox(width: PSpacing.sm),
                Expanded(
                  child: PStatTile(label: 'Sets', value: '${s.sets}'),
                ),
              ],
            ),
            if (s.records.isNotEmpty) ...[
              const SizedBox(height: PSpacing.xl),
              Row(
                children: [
                  Icon(Iconsax.cup, size: 16, color: p.done),
                  const SizedBox(width: PSpacing.sm),
                  PLabel('${s.records.length} personal record${s.records.length == 1 ? '' : 's'}', color: p.done),
                ],
              ),
              const SizedBox(height: PSpacing.sm),
              for (final r in s.records)
                Container(
                  margin: const EdgeInsets.only(bottom: PSpacing.sm),
                  padding: const EdgeInsets.symmetric(horizontal: PSpacing.lg, vertical: PSpacing.md),
                  decoration: BoxDecoration(
                    color: p.doneSoft,
                    borderRadius: BorderRadius.circular(PRadius.md + 2),
                    border: Border.all(color: p.done.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              Formatters.titleCase(r.exercise.name),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(r.type.label, style: text.bodySmall),
                          ],
                        ),
                      ),
                      Text(_recordValue(r), style: PType.numM.copyWith(color: p.text)),
                      const SizedBox(width: PSpacing.sm),
                      PTag('PR', color: p.done),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: PSpacing.xl),
            PButton(label: 'Done', expand: true, onPressed: Get.back),
          ],
        ),
      ),
    );
  }
}
