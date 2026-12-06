import 'package:flutter/material.dart';

import '../../../common/widgets/exercise/exercise_thumb.dart';
import '../../../common/widgets/text/p_tag.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../../../data/models/exercise.dart';
import '../../../utils/formatters/formatters.dart';

/// A row in the exercise picker: thumbnail, name, muscles · equipment, and the pick state.
class ExerciseListTile extends StatelessWidget {
  const ExerciseListTile({
    super.key,
    required this.exercise,
    required this.order,
    required this.added,
    required this.onTap,
    required this.onInfo,
  });

  final Exercise exercise;

  /// 1-based pick order; 0 = not picked.
  final int order;

  /// Already in the routine.
  final bool added;
  final VoidCallback onTap;
  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    final picked = order > 0;
    final sub = [
      Formatters.shortList(exercise.targetMuscles.map((m) => m.label).toList()),
      if (exercise.equipments.isNotEmpty) Formatters.titleCase(exercise.equipments.first),
    ].where((s) => s.isNotEmpty).join(' · ');
    return InkWell(
      onTap: added ? null : onTap,
      child: AnimatedContainer(
        duration: PMotion.fast,
        color: picked ? p.surface1 : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: PSpacing.page, vertical: 10),
        child: Row(
          children: [
            GestureDetector(
              onTap: onInfo,
              child: ExerciseThumb(asset: exercise.gifAsset),
            ),
            const SizedBox(width: PSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Formatters.titleCase(exercise.name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall!.copyWith(color: added ? p.textFaint : p.text),
                  ),
                  const SizedBox(height: 2),
                  Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: PSpacing.md),
            if (added)
              const PTag('Added')
            else
              AnimatedContainer(
                duration: PMotion.fast,
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: picked ? p.inverse : Colors.transparent,
                  border: Border.all(color: picked ? p.inverse : p.borderStrong, width: 1.5),
                ),
                child: picked
                    ? Text(
                        '$order',
                        style: PType.numS.copyWith(color: p.onInverse, fontWeight: FontWeight.w600, fontSize: 12),
                      )
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}
