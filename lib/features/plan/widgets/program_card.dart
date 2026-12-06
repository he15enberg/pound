import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/button/p_button.dart';
import '../../../common/widgets/p_section_card.dart';
import '../../../common/widgets/text/p_tag.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../data/programs/programs.dart';
import '../../../utils/formatters/formatters.dart';

/// A built-in program: name, summary, its days, and "Use program".
class ProgramCard extends StatelessWidget {
  const ProgramCard({super.key, required this.program, required this.onUse});

  final Program program;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    return PSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(program.name, style: text.titleLarge),
          const SizedBox(height: 4),
          Text(program.summary, style: text.bodySmall),
          const SizedBox(height: PSpacing.md),
          for (final r in program.routines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(width: 44, child: PTag(Formatters.weekdayShort(r.weekday))),
                  const SizedBox(width: PSpacing.sm),
                  Expanded(child: Text(r.name, style: text.bodyMedium)),
                  Text('${r.items.length} ex', style: text.bodySmall!.copyWith(color: p.textFaint)),
                ],
              ),
            ),
          const SizedBox(height: PSpacing.lg),
          PButton(label: 'Use program', icon: Iconsax.calendar_tick, expand: true, onPressed: onUse),
        ],
      ),
    );
  }
}
