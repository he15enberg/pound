import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/dialogs/p_dialogs.dart';
import '../../../common/widgets/exercise/exercise_thumb.dart';
import '../../../common/widgets/text/p_label.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../../../data/models/set_kind.dart';
import '../../../data/models/workout.dart';
import '../../../utils/formatters/formatters.dart';
import '../../routines/widgets/exercise_detail_sheet.dart';
import '../../routines/widgets/rest_picker_sheet.dart';
import '../controllers/workout_controller.dart';
import 'exercise_menu_sheet.dart';
import 'set_kind_sheet.dart';
import 'set_row.dart';

/// An exercise in the workout: header, column labels, set rows and "+ Add set".
class WorkoutExerciseCard extends StatelessWidget {
  const WorkoutExerciseCard({super.key, required this.exercise, required this.index, required this.count});

  final WorkoutExercise exercise;
  final int index;
  final int count;

  /// SET column labels: normal sets numbered 1, 2, 3…; other kinds show their letter.
  static List<String> labels(List<WorkoutSet> sets) {
    var n = 0;
    return [for (final s in sets) s.kind == SetKind.normal ? '${++n}' : s.kind.letter];
  }

  /// Last time's set for row [i]: warm-ups match warm-ups, working sets match working sets, by position.
  static PrevSet? previousFor(WorkoutExercise e, int i) {
    final isWarmup = e.sets[i].kind == SetKind.warmup;
    final pool = e.previous.where((x) => (x.kind == SetKind.warmup) == isWarmup).toList();
    final pos = e.sets.take(i).where((x) => (x.kind == SetKind.warmup) == isWarmup).length;
    return pos < pool.length ? pool[pos] : null;
  }

  @override
  Widget build(BuildContext context) {
    final c = WorkoutController.instance;
    final p = context.p;
    final text = Theme.of(context).textTheme;
    final e = exercise;
    final unit = c.unit;
    final rowLabels = labels(e.sets);
    final allDone = e.sets.isNotEmpty && e.doneCount == e.sets.length;

    Future<void> menu() async {
      final a = await PDialogs.sheet<ExerciseAction>(
        ExerciseMenuSheet(
          title: Formatters.titleCase(e.exercise.name),
          restSeconds: e.restSeconds,
          hasNote: e.notes != null,
          canMoveUp: index > 0,
          canMoveDown: index < count - 1,
        ),
      );
      switch (a) {
        case ExerciseAction.swap:
          await c.swapExercise(e);
        case ExerciseAction.rest:
          final r = await PDialogs.sheet<RestChoice>(RestPickerSheet(current: e.restSeconds));
          if (r == null) break;
          if (r.forAll) {
            for (final x in c.workout.value?.exercises ?? const <WorkoutExercise>[]) {
              c.setRest(x, r.seconds);
            }
          } else {
            c.setRest(e, r.seconds);
          }
        case ExerciseAction.note:
          final note = await PDialogs.text(title: 'Note', initial: e.notes, hint: 'Seat height 4, grip width…');
          if (note != null) c.setNote(e, note);
        case ExerciseAction.up:
          c.moveExercise(e, -1);
        case ExerciseAction.down:
          c.moveExercise(e, 1);
        case ExerciseAction.remove:
          await c.removeExercise(e);
        case null:
          break;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: PSpacing.md),
      decoration: BoxDecoration(
        color: p.surface1,
        borderRadius: PRadius.card,
        border: Border.all(color: p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(PSpacing.md, PSpacing.md, PSpacing.xs, PSpacing.sm),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => PDialogs.sheet(ExerciseDetailSheet(exercise: e.exercise)),
                  child: ExerciseThumb(asset: e.exercise.gifAsset, size: 40),
                ),
                const SizedBox(width: PSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Formatters.titleCase(e.exercise.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium,
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(Iconsax.timer_1, size: 13, color: p.textMuted),
                          const SizedBox(width: 4),
                          Text(Formatters.rest(e.restSeconds), style: PType.numS.copyWith(color: p.textMuted)),
                          Text('  ·  ', style: text.bodySmall),
                          Flexible(
                            child: Text(
                              '${e.doneCount}/${e.sets.length} sets',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.numS.copyWith(color: allDone ? p.done : p.textMuted),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: menu,
                  icon: Icon(Iconsax.more, color: p.textMuted, size: 20),
                ),
              ],
            ),
          ),
          if (e.notes != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(PSpacing.md, 0, PSpacing.md, PSpacing.sm),
              child: Text(e.notes!, style: text.bodySmall!.copyWith(fontStyle: FontStyle.italic)),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: PSpacing.md, vertical: 4),
            child: Row(
              children: [
                const SizedBox(
                  width: SetColumns.set,
                  child: Center(child: PLabel('Set')),
                ),
                const SizedBox(width: SetColumns.gap),
                const Expanded(flex: SetColumns.prevFlex, child: PLabel('Prev')),
                const SizedBox(width: SetColumns.gap),
                Expanded(
                  flex: SetColumns.kgFlex,
                  child: Center(child: PLabel(unit.name)),
                ),
                const SizedBox(width: SetColumns.gap),
                const Expanded(
                  flex: SetColumns.repsFlex,
                  child: Center(child: PLabel('Reps')),
                ),
                SizedBox(
                  width: SetColumns.check,
                  child: Center(child: Icon(Icons.check_rounded, size: 14, color: p.textMuted)),
                ),
              ],
            ),
          ),
          for (final (i, s) in e.sets.indexed)
            SetRow(
              key: ValueKey(s.id),
              set: s,
              label: rowLabels[i],
              previous: previousFor(e, i),
              unit: unit,
              onToggle: () => c.toggleSet(e, s),
              onWeight: (v) => c.setWeight(e, s, v),
              onReps: (v) => c.setReps(e, s, v),
              onDelete: () => c.deleteSet(e, s),
              onCopyPrevious: () {
                final prev = previousFor(e, e.sets.indexOf(s));
                if (prev != null) c.copyPrevious(e, s, prev);
              },
              onKindTap: () async {
                final r = await PDialogs.sheet<SetKindChoice>(SetKindSheet(current: s.kind));
                if (r == null) return;
                if (r.delete) return c.deleteSet(e, s);
                if (r.kind != null) c.setKind(e, s, r.kind!);
              },
            ),
          InkWell(
            onTap: () => c.addSet(e),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: PSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.add, size: 16, color: p.textMuted),
                  const SizedBox(width: 6),
                  Text('Add set', style: text.labelLarge!.copyWith(color: p.textMuted)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
