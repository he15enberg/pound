import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/text/p_label.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../utils/formatters/formatters.dart';

enum ExerciseAction { swap, rest, note, up, down, remove }

/// Actions for an exercise in the workout.
class ExerciseMenuSheet extends StatelessWidget {
  const ExerciseMenuSheet({
    super.key,
    required this.title,
    required this.restSeconds,
    required this.hasNote,
    required this.canMoveUp,
    required this.canMoveDown,
  });

  final String title;
  final int restSeconds;
  final bool hasNote;
  final bool canMoveUp;
  final bool canMoveDown;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    Widget tile(IconData icon, String label, ExerciseAction a, {String? trailing, Color? color, bool enabled = true}) =>
        ListTile(
          enabled: enabled,
          leading: Icon(icon, size: 20, color: color ?? (enabled ? p.text : p.textFaint)),
          title: Text(label, style: TextStyle(color: color)),
          trailing: trailing == null ? null : Text(trailing, style: TextStyle(color: p.textMuted)),
          onTap: () => Get.back(result: a),
        );
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(PSpacing.page, 0, PSpacing.page, PSpacing.sm),
            child: PLabel(title),
          ),
          tile(Iconsax.repeat, 'Swap exercise', ExerciseAction.swap),
          tile(Iconsax.timer_1, 'Rest time', ExerciseAction.rest, trailing: Formatters.rest(restSeconds)),
          tile(Iconsax.note_1, hasNote ? 'Edit note' : 'Add note', ExerciseAction.note),
          tile(Iconsax.arrow_up_2, 'Move up', ExerciseAction.up, enabled: canMoveUp),
          tile(Iconsax.arrow_down_2, 'Move down', ExerciseAction.down, enabled: canMoveDown),
          Divider(height: PSpacing.lg, color: p.border),
          tile(Iconsax.trash, 'Remove exercise', ExerciseAction.remove, color: p.danger),
          const SizedBox(height: PSpacing.sm),
        ],
      ),
    );
  }
}
