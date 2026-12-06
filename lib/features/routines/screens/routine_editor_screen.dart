import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/appbar/p_appbar.dart';
import '../../../common/widgets/button/p_button.dart';
import '../../../common/widgets/dialogs/p_dialogs.dart';
import '../../../common/widgets/text/p_label.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../utils/formatters/formatters.dart';
import '../controllers/routine_editor_controller.dart';
import '../widgets/exercise_detail_sheet.dart';
import '../widgets/rest_picker_sheet.dart';
import '../widgets/routine_exercise_card.dart';
import 'exercise_picker_screen.dart';

/// Create or edit a routine. Returns the routine id when saved.
class RoutineEditorScreen extends StatelessWidget {
  const RoutineEditorScreen({super.key});

  static Future<String?> open({String? routineId}) => Get.to<String>(
    () => const RoutineEditorScreen(),
    binding: BindingsBuilder(() {
      Get.put(RoutineEditorController(routineId: routineId));
    }),
    preventDuplicates: false,
  )!;

  @override
  Widget build(BuildContext context) {
    final c = RoutineEditorController.instance;
    final p = context.p;
    final text = Theme.of(context).textTheme;

    Future<void> leave() async {
      if (await c.confirmLeave()) Get.back();
    }

    Future<void> addExercises() async {
      final ids = await ExercisePickerScreen.open(alreadyAdded: c.items.map((i) => i.exercise.id).toSet());
      if (ids != null && ids.isNotEmpty) await c.addExercises(ids);
    }

    Future<void> editWeight(int i) async {
      final unit = c.unit;
      final current = c.items[i].weightKg;
      final v = await PDialogs.number(
        title: 'Target weight',
        suffix: unit.name,
        initial: current == null ? null : Formatters.toUnit(current, unit),
      );
      if (v != null) c.setWeight(i, Formatters.toKg(v, unit));
    }

    Future<void> editRest(int i) async {
      final r = await PDialogs.sheet<RestChoice>(RestPickerSheet(current: c.items[i].restSeconds));
      if (r == null) return;
      r.forAll ? c.setRestForAll(r.seconds) : c.setRest(i, r.seconds);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leave();
      },
      child: Scaffold(
        appBar: PAppBar(
          title: c.isNew ? 'New routine' : 'Edit routine',
          showBack: true,
          onBack: leave,
          actions: [
            if (!c.isNew)
              IconButton(
                onPressed: c.delete,
                icon: Icon(Iconsax.trash, size: 20, color: p.danger),
                tooltip: 'Delete routine',
              ),
          ],
        ),
        body: Obx(() {
          if (c.loading.value) return const Center(child: CircularProgressIndicator(strokeWidth: 2));
          final items = c.items.toList();
          final unit = c.unit;
          return ReorderableListView.builder(
            padding: const EdgeInsets.fromLTRB(PSpacing.page, 0, PSpacing.page, PSpacing.section),
            buildDefaultDragHandles: false,
            proxyDecorator: (child, _, _) => Material(color: Colors.transparent, child: child),
            onReorderItem: c.reorder,
            header: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: c.nameController,
                  autofocus: c.isNew,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 40,
                  style: text.headlineMedium,
                  decoration: InputDecoration(
                    hintText: 'Routine name',
                    hintStyle: text.headlineMedium!.copyWith(color: p.textFaint),
                    filled: false,
                    counterText: '',
                    contentPadding: const EdgeInsets.symmetric(vertical: PSpacing.sm),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
                const SizedBox(height: PSpacing.xs),
                PLabel(
                  items.isEmpty
                      ? 'Add exercises to get started'
                      : '${items.length} exercise${items.length == 1 ? '' : 's'} · ${c.totalSets} sets · ~${c.estimatedMinutes} min',
                ),
                const SizedBox(height: PSpacing.lg),
              ],
            ),
            footer: Padding(
              padding: const EdgeInsets.only(top: PSpacing.xs),
              child: items.isEmpty
                  ? _EmptyExercises(onAdd: addExercises)
                  : PButton(
                      label: 'Add exercises',
                      icon: Iconsax.add,
                      kind: PButtonKind.secondary,
                      expand: true,
                      onPressed: addExercises,
                    ),
            ),
            itemCount: items.length,
            itemBuilder: (_, i) => RoutineExerciseCard(
              key: items[i].key,
              index: i,
              item: items[i],
              unit: unit,
              onSets: (d) => c.changeSets(i, d),
              onReps: (d) => c.changeReps(i, d),
              onWeightStep: (d) => c.changeWeight(i, d, Formatters.weightStepKg(unit)),
              onWeightTap: () => editWeight(i),
              onRestTap: () => editRest(i),
              onRemove: () => c.removeAt(i),
              onInfo: () => PDialogs.sheet(ExerciseDetailSheet(exercise: items[i].exercise)),
            ),
          );
        }),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(PSpacing.page, PSpacing.sm, PSpacing.page, PSpacing.md),
            child: Obx(
              () => PButton(
                label: c.saving.value ? 'Saving…' : (c.isNew ? 'Create routine' : 'Save changes'),
                expand: true,
                onPressed: c.canSave ? c.save : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyExercises extends StatelessWidget {
  const _EmptyExercises({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onAdd,
      borderRadius: PRadius.card,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: PSpacing.section, horizontal: PSpacing.lg),
        decoration: BoxDecoration(
          borderRadius: PRadius.card,
          border: Border.all(color: p.borderStrong),
        ),
        child: Column(
          children: [
            Icon(Iconsax.add_circle, color: p.text, size: 26),
            const SizedBox(height: PSpacing.md),
            Text('Add exercises', style: text.titleMedium),
            const SizedBox(height: PSpacing.xs),
            Text(
              'Search the library and pick as many as you like.',
              style: text.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
