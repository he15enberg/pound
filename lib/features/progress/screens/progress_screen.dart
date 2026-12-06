import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/appbar/p_appbar.dart';
import '../../../common/widgets/p_empty_state.dart';

/// Placeholder until the feature is built: This week's streak, history and lifts over time.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: PAppBar(title: 'Progress'),
      body: PEmptyState(
        icon: Iconsax.chart_2,
        title: 'Coming soon',
        message: "This week's streak, history and lifts over time.",
      ),
    );
  }
}
