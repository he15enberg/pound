import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/appbar/p_appbar.dart';
import '../../../common/widgets/p_empty_state.dart';

/// Placeholder until the feature is built: pick a routine for each day of the week.
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: PAppBar(title: 'Plan', overline: 'Your week'),
      body: PEmptyState(
        icon: Iconsax.calendar_1,
        overline: 'Coming soon',
        title: 'Weekly plan',
        message: 'Pick a routine for each day of the week.',
      ),
    );
  }
}
