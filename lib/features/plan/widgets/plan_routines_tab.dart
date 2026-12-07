import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/button/p_button.dart';
import '../../../common/widgets/p_empty_state.dart';
import '../../../common/widgets/p_section_card.dart';
import '../../../common/widgets/text/p_section_heading.dart';
import '../../../core/theme/p_tokens.dart';
import '../../workout/controllers/workout_controller.dart';
import '../controllers/plan_controller.dart';
import '../screens/programs_screen.dart';
import 'routine_card.dart';

/// Routines tab: create / browse programs, then your routines.
class PlanRoutinesTab extends StatelessWidget {
  const PlanRoutinesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final c = PlanController.instance;
    return Obx(() {
      final routines = c.routines.toList();
      return ListView(
        padding: const EdgeInsets.fromLTRB(PSpacing.page, PSpacing.lg, PSpacing.page, PSpacing.section),
        children: [
          Row(
            children: [
              Expanded(
                child: _ActionTile(
                  icon: Iconsax.add,
                  title: 'New routine',
                  subtitle: 'Build your own',
                  onTap: c.newRoutine,
                ),
              ),
              const SizedBox(width: PSpacing.sm),
              Expanded(
                child: _ActionTile(
                  icon: Iconsax.element_3,
                  title: 'Programs',
                  subtitle: 'Ready-made weeks',
                  onTap: ProgramsScreen.open,
                ),
              ),
            ],
          ),
          PSectionHeading(title: 'Your routines', actionLabel: routines.isEmpty ? null : '${routines.length}'),
          if (c.loading.value)
            const SizedBox.shrink()
          else if (routines.isEmpty)
            PSectionCard(
              child: PEmptyState(
                icon: Iconsax.element_3,
                title: 'No routines yet',
                message: 'Create one, or start from a ready-made program.',
                action: PButton(label: 'Browse programs', icon: Iconsax.element_3, onPressed: ProgramsScreen.open),
              ),
            )
          else
            for (final r in routines)
              Padding(
                padding: const EdgeInsets.only(bottom: PSpacing.sm),
                child: RoutineCard(
                  routine: r,
                  days: c.daysFor(r.id),
                  onTap: () => c.editRoutine(r.id),
                  onStart: () => WorkoutController.instance.start(routineId: r.id),
                ),
              ),
        ],
      );
    });
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    return PSectionCard(
      onTap: onTap,
      padding: const EdgeInsets.all(PSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: p.surface3, borderRadius: BorderRadius.circular(PRadius.sm)),
            child: Icon(icon, size: 18, color: p.text),
          ),
          const SizedBox(height: PSpacing.md),
          Text(title, style: text.titleSmall),
          const SizedBox(height: 2),
          Text(subtitle, style: text.bodySmall),
        ],
      ),
    );
  }
}
