import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/appbar/p_appbar.dart';
import '../../../common/widgets/brand/pound_lockup.dart';
import '../../../common/widgets/p_section_card.dart';
import '../../../common/widgets/text/p_section_heading.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../data/models/weight_unit.dart';
import '../../../utils/constants/text_strings.dart';
import '../controllers/settings_controller.dart';
import '../widgets/settings_option_group.dart';

/// Settings. For now: theme and weight unit (both saved in the database).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = SettingsController.instance;
    final p = context.p;
    return Scaffold(
      appBar: const PAppBar(title: 'Settings', overline: 'Preferences'),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: PSpacing.page),
        children: [
          const PSectionHeading(title: 'Appearance'),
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
                    options: const {WeightUnit.kg: 'Kilograms', WeightUnit.lb: 'Pounds'},
                    selected: s.weightUnit,
                    onSelected: c.setWeightUnit,
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: PSpacing.section * 1.5),
          const Center(child: PoundLockup(height: 28)),
          const SizedBox(height: PSpacing.md),
          Center(
            child: Text(AppTexts.tagline, style: Theme.of(context).textTheme.bodySmall!.copyWith(color: p.textFaint)),
          ),
          const SizedBox(height: PSpacing.section),
        ],
      ),
    );
  }
}
