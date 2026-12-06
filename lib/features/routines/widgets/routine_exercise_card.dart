import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/exercise/exercise_thumb.dart';
import '../../../common/widgets/inputs/p_stepper.dart';
import '../../../common/widgets/p_section_card.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../../../data/models/weight_unit.dart';
import '../../../utils/formatters/formatters.dart';
import '../controllers/routine_editor_controller.dart';

/// An exercise in the routine editor: header (thumb, name, remove, drag) and target steppers.
class RoutineExerciseCard extends StatelessWidget {
  const RoutineExerciseCard({
    super.key,
    required this.index,
    required this.item,
    required this.unit,
    required this.onSets,
    required this.onReps,
    required this.onWeightStep,
    required this.onWeightTap,
    required this.onRestTap,
    required this.onRemove,
    required this.onInfo,
  });

  final int index;
  final EditorItem item;
  final WeightUnit unit;
  final ValueChanged<int> onSets;
  final ValueChanged<int> onReps;
  final ValueChanged<int> onWeightStep;
  final VoidCallback onWeightTap;
  final VoidCallback onRestTap;
  final VoidCallback onRemove;
  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    final e = item.exercise;
    return Padding(
      padding: const EdgeInsets.only(bottom: PSpacing.sm),
      child: PSectionCard(
        padding: const EdgeInsets.fromLTRB(PSpacing.md, PSpacing.md, PSpacing.xs, PSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: onInfo,
                  child: ExerciseThumb(asset: e.gifAsset, size: 44),
                ),
                const SizedBox(width: PSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Formatters.titleCase(e.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(Formatters.shortList(e.targetMuscles.map((m) => m.label).toList()), style: text.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onRemove,
                  icon: Icon(Iconsax.close_circle, size: 20, color: p.textMuted),
                  tooltip: 'Remove',
                ),
                ReorderableDragStartListener(
                  index: index,
                  child: Padding(
                    padding: const EdgeInsets.all(PSpacing.sm),
                    child: Icon(Iconsax.menu, size: 20, color: p.textMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: PSpacing.md),
            Padding(
              padding: const EdgeInsets.only(right: PSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: PStepper(
                      label: 'Sets',
                      value: '${item.sets}',
                      onMinus: item.sets > 1 ? () => onSets(-1) : null,
                      onPlus: item.sets < 20 ? () => onSets(1) : null,
                    ),
                  ),
                  const SizedBox(width: PSpacing.sm),
                  Expanded(
                    child: PStepper(
                      label: 'Reps',
                      value: '${item.reps}',
                      onMinus: item.reps > 1 ? () => onReps(-1) : null,
                      onPlus: item.reps < 100 ? () => onReps(1) : null,
                    ),
                  ),
                  const SizedBox(width: PSpacing.sm),
                  Expanded(
                    child: PStepper(
                      label: unit.name,
                      value: Formatters.targetWeight(item.weightKg, unit),
                      onMinus: (item.weightKg ?? 0) > 0 ? () => onWeightStep(-1) : null,
                      onPlus: () => onWeightStep(1),
                      onTapValue: onWeightTap,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: PSpacing.sm),
            InkWell(
              onTap: onRestTap,
              borderRadius: BorderRadius.circular(PRadius.sm),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Iconsax.timer_1, size: 15, color: p.textMuted),
                    const SizedBox(width: 6),
                    Text('Rest ', style: text.bodySmall),
                    Text(Formatters.rest(item.restSeconds), style: PType.numS.copyWith(color: p.text)),
                    const SizedBox(width: 2),
                    Icon(Iconsax.arrow_down_1, size: 13, color: p.textMuted),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
