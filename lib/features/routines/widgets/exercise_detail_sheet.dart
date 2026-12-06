import 'package:flutter/material.dart';

import '../../../common/widgets/text/p_label.dart';
import '../../../common/widgets/text/p_tag.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../../../data/models/exercise.dart';
import '../../../utils/formatters/formatters.dart';

/// Exercise details: the animated demo, muscles, equipment and steps.
class ExerciseDetailSheet extends StatelessWidget {
  const ExerciseDetailSheet({super.key, required this.exercise});

  final Exercise exercise;

  static const _greyscale = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    final steps = exercise.instructions.map((s) => s.replaceFirst(RegExp(r'^Step:\s*\d+\s*'), '')).toList();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (_, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(PSpacing.page, 0, PSpacing.page, PSpacing.section),
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(PRadius.lg),
              border: Border.all(color: p.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: ColorFiltered(
              colorFilter: _greyscale,
              child: Image.asset(exercise.gifAsset, fit: BoxFit.contain, gaplessPlayback: true),
            ),
          ),
          const SizedBox(height: PSpacing.xl),
          Text(Formatters.titleCase(exercise.name), style: text.headlineSmall),
          const SizedBox(height: PSpacing.md),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final m in exercise.targetMuscles) PTag(m.label, solid: true),
              for (final m in exercise.secondaryMuscles) PTag(m.label),
              for (final e in exercise.equipments) PTag(e),
            ],
          ),
          if (steps.isNotEmpty) ...[
            const SizedBox(height: PSpacing.xxl),
            const PLabel('How to'),
            const SizedBox(height: PSpacing.sm),
            for (final (i, s) in steps.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 26,
                      child: Text('${i + 1}'.padLeft(2, '0'), style: PType.numS.copyWith(color: p.textFaint)),
                    ),
                    Expanded(
                      child: Text(s, style: text.bodyMedium!.copyWith(color: p.textMuted)),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
