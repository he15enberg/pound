import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/appbar/p_appbar.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../data/programs/programs.dart';
import '../controllers/plan_controller.dart';
import '../widgets/program_card.dart';

/// Ready-made weekly programs. Using one adds its routines and plans the week.
class ProgramsScreen extends StatelessWidget {
  const ProgramsScreen({super.key});

  static Future<void> open() async => Get.to<void>(() => const ProgramsScreen());

  @override
  Widget build(BuildContext context) {
    final c = PlanController.instance;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: const PAppBar(title: 'Programs', showBack: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(PSpacing.page, PSpacing.xs, PSpacing.page, PSpacing.section),
        children: [
          Text(
            'A full week of routines in one tap. Your own routines are kept; only the weekly plan changes.',
            style: text.bodySmall,
          ),
          const SizedBox(height: PSpacing.lg),
          for (final program in Programs.all)
            Padding(
              padding: const EdgeInsets.only(bottom: PSpacing.md),
              child: ProgramCard(
                program: program,
                onUse: () async {
                  if (!await c.applyProgram(program)) return;
                  c.tab.value = 0;
                  Get.back();
                },
              ),
            ),
        ],
      ),
    );
  }
}
