import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/appbar/p_appbar.dart';
import '../../../common/widgets/p_section_card.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../data/models/weight_unit.dart';
import '../controllers/settings_controller.dart';
import '../widgets/settings_option_group.dart';

/// Settings. For now: theme and weight unit (both saved in the database).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = SettingsController.instance;
    return Scaffold(
      appBar: const PAppBar(title: 'Settings'),
      body: ListView(
        padding: const EdgeInsets.all(PSpacing.page),
        children: [
          PSectionCard(
            child: Obx(() {
              final s = c.settings.value;
              return Column(
                children: [
                  SettingsOptionGroup<String>(
                    label: 'Theme',
                    options: const {'system': 'System', 'light': 'Light', 'dark': 'Dark'},
                    selected: s.themeMode,
                    onSelected: c.setThemeMode,
                  ),
                  const SizedBox(height: PSpacing.xl),
                  SettingsOptionGroup<WeightUnit>(
                    label: 'Weight unit',
                    options: const {WeightUnit.kg: 'kg', WeightUnit.lb: 'lb'},
                    selected: s.weightUnit,
                    onSelected: c.setWeightUnit,
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
