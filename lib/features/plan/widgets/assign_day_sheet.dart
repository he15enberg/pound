import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/button/p_button.dart';
import '../../../common/widgets/text/p_label.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../utils/formatters/formatters.dart';
import '../controllers/plan_controller.dart';

/// Pick what happens on a weekday: a routine or rest. Selecting saves straight away.
class AssignDaySheet extends StatelessWidget {
  const AssignDaySheet({super.key, required this.weekday});

  final int weekday;

  @override
  Widget build(BuildContext context) {
    final c = PlanController.instance;
    final text = Theme.of(context).textTheme;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.7;

    void pick(String? id) {
      Get.back();
      if (c.week[weekday] != id) c.assign(weekday, id);
    }

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Obx(() {
          final current = c.week[weekday];
          return ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(PSpacing.page, 0, PSpacing.page, PSpacing.lg),
            children: [
              const PLabel('Plan for'),
              const SizedBox(height: PSpacing.xs),
              Text(Formatters.weekdayLong(weekday), style: text.headlineSmall),
              const SizedBox(height: PSpacing.lg),
              _Option(
                icon: Iconsax.moon,
                title: 'Rest day',
                subtitle: 'No workout planned',
                selected: current == null,
                onTap: () => pick(null),
              ),
              for (final r in c.routines)
                _Option(
                  icon: Iconsax.flash_1,
                  title: r.name,
                  subtitle: r.subtitle,
                  selected: current == r.id,
                  onTap: () => pick(r.id),
                ),
              const SizedBox(height: PSpacing.md),
              PButton(
                label: 'New routine',
                icon: Iconsax.add,
                kind: PButtonKind.secondary,
                expand: true,
                onPressed: () {
                  Get.back();
                  c.newRoutine(forWeekday: weekday);
                },
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: PSpacing.sm),
      child: Material(
        color: selected ? p.surface2 : p.surface1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PRadius.md + 2),
          side: BorderSide(color: selected ? p.text : p.border, width: selected ? 1.5 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: PSpacing.lg, vertical: 14),
            child: Row(
              children: [
                Icon(icon, size: 20, color: selected ? p.text : p.textMuted),
                const SizedBox(width: PSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(subtitle, style: text.bodySmall),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: PMotion.fast,
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? p.inverse : Colors.transparent,
                    border: Border.all(color: selected ? p.inverse : p.borderStrong, width: 1.5),
                  ),
                  child: selected ? Icon(Icons.check_rounded, size: 14, color: p.onInverse) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
