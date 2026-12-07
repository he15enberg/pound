import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/appbar/p_appbar.dart';
import '../../../common/widgets/inputs/p_segmented_tabs.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../utils/helpers/helper_functions.dart';
import '../controllers/plan_controller.dart';
import '../widgets/plan_routines_tab.dart';
import '../widgets/plan_week_tab.dart';

/// Plan: [ Week | Routines ]. Swipe or tap to switch.
class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  final c = PlanController.instance;
  late final _pages = PageController(initialPage: c.tab.value);
  late final Worker _sync;

  @override
  void initState() {
    super.initState();
    // follow tab changes made elsewhere (e.g. after using a program)
    _sync = ever<int>(c.tab, (i) {
      if (_pages.hasClients && (_pages.page?.round() ?? i) != i) {
        _pages.animateToPage(i, duration: PMotion.normal, curve: PMotion.curve);
      }
    });
  }

  @override
  void dispose() {
    _sync.dispose();
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PAppBar(
        title: 'Plan',
        overline: 'Week ${HelperFunctions.isoWeek(DateTime.now())}',
        actions: [IconButton(onPressed: c.newRoutine, icon: const Icon(Iconsax.add), tooltip: 'New routine')],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(PSpacing.page, PSpacing.xs, PSpacing.page, 0),
            child: Obx(
              () => PSegmentedTabs(
                labels: const ['Week', 'Routines'],
                index: c.tab.value,
                onChanged: (i) {
                  c.tab.value = i;
                  _pages.animateToPage(i, duration: PMotion.normal, curve: PMotion.curve);
                },
              ),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pages,
              onPageChanged: (i) => c.tab.value = i,
              children: const [PlanWeekTab(), PlanRoutinesTab()],
            ),
          ),
        ],
      ),
    );
  }
}
