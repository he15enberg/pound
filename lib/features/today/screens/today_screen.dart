import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/appbar/p_appbar.dart';
import '../../../common/widgets/p_empty_state.dart';

/// Placeholder until the feature is built: Today's planned workout and a Start button.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: PAppBar(title: 'Today'),
      body: PEmptyState(
        icon: Iconsax.flash_1,
        title: 'Coming soon',
        message: "Today's planned workout and a Start button.",
      ),
    );
  }
}
