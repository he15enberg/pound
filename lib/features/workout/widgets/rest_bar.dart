import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/p_progress_bar.dart';
import '../../../common/widgets/text/p_label.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../../../utils/formatters/formatters.dart';
import '../controllers/workout_controller.dart';

/// Amber rest countdown with −15 / +15 / Skip. The only amber on screen.
class RestBar extends StatelessWidget {
  const RestBar({super.key});

  @override
  Widget build(BuildContext context) {
    final c = WorkoutController.instance;
    final p = context.p;
    return Obx(() {
      final remaining = c.restRemaining;
      final running = c.restEndsAt.value != null && remaining > 0;
      return AnimatedSize(
        duration: PMotion.normal,
        curve: PMotion.curve,
        child: !running
            ? const SizedBox(width: double.infinity)
            : Container(
                margin: const EdgeInsets.fromLTRB(PSpacing.page, 0, PSpacing.page, PSpacing.md),
                padding: const EdgeInsets.fromLTRB(PSpacing.lg, PSpacing.md, PSpacing.sm, PSpacing.md),
                decoration: BoxDecoration(
                  color: p.restSoft,
                  borderRadius: BorderRadius.circular(PRadius.lg),
                  border: Border.all(color: p.rest.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        PLabel('Rest', color: p.rest),
                        const SizedBox(width: PSpacing.md),
                        Text(Formatters.clock(remaining), style: PType.numL.copyWith(color: p.rest)),
                        const Spacer(),
                        _Btn(label: '−15', onTap: () => c.adjustRest(-15)),
                        _Btn(label: '+15', onTap: () => c.adjustRest(15)),
                        _Btn(label: 'Skip', onTap: c.skipRest),
                      ],
                    ),
                    const SizedBox(height: PSpacing.sm),
                    Padding(
                      padding: const EdgeInsets.only(right: PSpacing.sm),
                      child: PProgressBar(
                        value: c.restProgress,
                        color: p.rest,
                        trackColor: p.rest.withValues(alpha: 0.18),
                      ),
                    ),
                  ],
                ),
              ),
      );
    });
  }
}

class _Btn extends StatelessWidget {
  const _Btn({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(PRadius.pill),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Text(
          label,
          style: PType.numS.copyWith(color: p.rest, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
