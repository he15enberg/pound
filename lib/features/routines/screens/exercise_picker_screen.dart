import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/appbar/p_appbar.dart';
import '../../../common/widgets/button/p_button.dart';
import '../../../common/widgets/dialogs/p_dialogs.dart';
import '../../../common/widgets/inputs/p_filter_chips.dart';
import '../../../common/widgets/inputs/p_search_field.dart';
import '../../../common/widgets/p_empty_state.dart';
import '../../../common/widgets/text/p_label.dart';
import '../../../core/equipment.dart';
import '../../../core/muscles.dart';
import '../../../core/theme/p_tokens.dart';
import '../controllers/exercise_picker_controller.dart';
import '../widgets/exercise_detail_sheet.dart';
import '../widgets/exercise_list_tile.dart';

/// Pick exercises from the library (search + muscle + equipment filters). Returns the picked ids in order.
class ExercisePickerScreen extends StatelessWidget {
  const ExercisePickerScreen({super.key});

  static Future<List<String>?> open({Set<String> alreadyAdded = const {}, bool single = false}) => Get.to<List<String>>(
    () => const ExercisePickerScreen(),
    binding: BindingsBuilder(() {
      Get.put(ExercisePickerController(alreadyAdded: alreadyAdded, single: single));
    }),
    preventDuplicates: false,
  )!;

  @override
  Widget build(BuildContext context) {
    final c = ExercisePickerController.instance;
    final p = context.p;
    return Scaffold(
      appBar: PAppBar(title: c.single ? 'Choose exercise' : 'Add exercises', showBack: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(PSpacing.page, PSpacing.xs, PSpacing.page, PSpacing.md),
            child: PSearchField(hint: 'Search 1,500 exercises', onChanged: (v) => c.query.value = v),
          ),
          Obx(
            () => PFilterChips<MuscleGroup>(
              options: {for (final g in MuscleGroup.values) g: g.label},
              selected: c.muscle.value,
              onSelected: (v) => c.muscle.value = v,
              allLabel: 'All muscles',
            ),
          ),
          const SizedBox(height: PSpacing.sm),
          Obx(
            () => PFilterChips<EquipmentGroup>(
              options: {for (final g in EquipmentGroup.values) g: g.label},
              selected: c.equipment.value,
              onSelected: (v) => c.equipment.value = v,
              allLabel: 'Any equipment',
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(PSpacing.page, PSpacing.lg, PSpacing.page, PSpacing.sm),
            child: Row(children: [Obx(() => PLabel(c.loading.value ? 'Loading' : '${c.results.length} exercises'))]),
          ),
          Divider(height: 1, color: p.border),
          Expanded(
            child: Obx(() {
              if (c.loading.value) return const Center(child: CircularProgressIndicator(strokeWidth: 2));
              if (c.results.isEmpty) {
                return const PEmptyState(
                  icon: Iconsax.search_normal_1,
                  title: 'No exercises found',
                  message: 'Try another name or clear a filter.',
                );
              }
              final picked = c.selected.toList(); // read inside Obx so ticks rebuild
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 100),
                itemCount: c.results.length,
                itemBuilder: (_, i) {
                  final e = c.results[i];
                  return ExerciseListTile(
                    exercise: e,
                    order: picked.indexOf(e.id) + 1,
                    added: c.alreadyAdded.contains(e.id),
                    onTap: () => c.toggle(e.id),
                    onInfo: () => PDialogs.sheet(ExerciseDetailSheet(exercise: e)),
                  );
                },
              );
            }),
          ),
        ],
      ),
      bottomNavigationBar: c.single
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(PSpacing.page, PSpacing.sm, PSpacing.page, PSpacing.md),
                child: Obx(() {
                  final n = c.selected.length;
                  return PButton(
                    label: n == 0 ? 'Select exercises' : 'Add $n exercise${n == 1 ? '' : 's'}',
                    expand: true,
                    onPressed: n == 0 ? null : c.done,
                  );
                }),
              ),
            ),
    );
  }
}
