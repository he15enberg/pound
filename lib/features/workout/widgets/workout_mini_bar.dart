import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../../../utils/formatters/formatters.dart';
import '../controllers/workout_controller.dart';

/// Slim bar above the tabs while a workout runs: name, rest, clock. Tap to return to it.
class WorkoutMiniBar extends StatelessWidget {
  const WorkoutMiniBar({super.key});

  @override
  Widget build(BuildContext context) {
    final c = WorkoutController.instance;
    final p = context.p;
    final text = Theme.of(context).textTheme;
    return Obx(() {
      final w = c.workout.value;
      final resting = c.restEndsAt.value != null && c.restRemaining > 0;
      return AnimatedSize(
        duration: PMotion.normal,
        curve: PMotion.curve,
        child: w == null
            ? const SizedBox(width: double.infinity)
            : Material(
                color: p.surface1,
                child: InkWell(
                  onTap: c.open,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: p.border)),
                    ),
                    padding: const EdgeInsets.fromLTRB(PSpacing.page, PSpacing.md, PSpacing.md, PSpacing.md),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: p.done, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: PSpacing.md),
                        Expanded(
                          child: Text(w.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                        ),
                        if (resting) ...[
                          Text('REST ', style: PType.label.copyWith(color: p.rest)),
                          Text(Formatters.clock(c.restRemaining), style: PType.numM.copyWith(color: p.rest)),
                          const SizedBox(width: PSpacing.md),
                        ],
                        Text(Formatters.clock(c.elapsed.inSeconds), style: PType.numM.copyWith(color: p.text)),
                        const SizedBox(width: PSpacing.xs),
                        Icon(Iconsax.arrow_up_2, size: 18, color: p.textMuted),
                      ],
                    ),
                  ),
                ),
              ),
      );
    });
  }
}
