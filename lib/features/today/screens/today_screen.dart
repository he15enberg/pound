import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/appbar/p_appbar.dart';
import '../../../common/widgets/button/p_button.dart';
import '../../../common/widgets/p_empty_state.dart';
import '../../../common/widgets/p_section_card.dart';
import '../../../common/widgets/p_week_strip.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../navigation_menu.dart';
import '../../../utils/helpers/helper_functions.dart';

/// Placeholder until the feature is built: this week's strip and today's planned workout with a Start button.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monday = HelperFunctions.startOfWeek(now);
    return Scaffold(
      appBar: PAppBar(
        title: 'Today',
        overline: '${DateFormat('EEE · d MMM').format(now)} · week ${HelperFunctions.isoWeek(now)}',
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: PSpacing.page, vertical: PSpacing.sm),
        children: [
          PWeekStrip(
            days: List.filled(7, PDayState.rest),
            today: now.weekday,
            dates: [for (var i = 0; i < 7; i++) monday.add(Duration(days: i)).day],
          ),
          const SizedBox(height: PSpacing.lg),
          PSectionCard(
            child: PEmptyState(
              icon: Iconsax.calendar_1,
              overline: 'Rest day',
              title: 'Nothing planned today',
              message: 'Set up your weekly plan to see your workout here.',
              action: PButton(
                label: 'Plan your week',
                icon: Iconsax.add,
                onPressed: () => NavigationController.instance.select(1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
