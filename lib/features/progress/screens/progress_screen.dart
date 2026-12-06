import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/appbar/p_appbar.dart';
import '../../../common/widgets/p_empty_state.dart';

/// Placeholder until the feature is built: streak, history and lifts over time.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: PAppBar(title: 'Progress', overline: 'Last 12 weeks'),
      body: PEmptyState(
        icon: Iconsax.chart_2,
        overline: 'Coming soon',
        title: 'Progress',
        message: "This week's streak, history and lifts over time.",
      ),
    );
  }
}
