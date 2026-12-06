import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import 'core/theme/p_tokens.dart';
import 'features/plan/controllers/plan_controller.dart';
import 'features/plan/screens/plan_screen.dart';
import 'features/progress/screens/progress_screen.dart';
import 'features/settings/controllers/settings_controller.dart';
import 'features/settings/screens/settings_screen.dart';
import 'features/today/screens/today_screen.dart';
import 'features/workout/controllers/workout_controller.dart';
import 'features/workout/widgets/workout_mini_bar.dart';
import 'utils/constants/text_strings.dart';

/// Bottom tab bar: Today, Plan, Progress, Settings.
/// Selected tab = full-strength text colour with a short bar above it; no coloured pill.
class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  static const _tabs = [
    (Iconsax.flash_1, AppTexts.tabToday),
    (Iconsax.calendar_1, AppTexts.tabPlan),
    (Iconsax.chart_2, AppTexts.tabProgress),
    (Iconsax.setting_2, AppTexts.tabSettings),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NavigationController());
    final p = context.p;
    return Scaffold(
      body: Obx(() => IndexedStack(index: controller.selectedIndex.value, children: controller.screens)),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const WorkoutMiniBar(),
          Obx(() {
            final selected = controller.selectedIndex.value;
            return DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: p.border)),
              ),
              child: Stack(
                children: [
                  NavigationBar(
                    selectedIndex: selected,
                    onDestinationSelected: controller.select,
                    destinations: [
                      for (final (icon, label) in _tabs) NavigationDestination(icon: Icon(icon), label: label),
                    ],
                  ),
                  // the indicator bar above the selected tab
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedAlign(
                        duration: PMotion.normal,
                        curve: PMotion.curve,
                        alignment: Alignment(-1 + selected * 2 / (_tabs.length - 1), -1),
                        child: FractionallySizedBox(
                          widthFactor: 1 / _tabs.length,
                          child: Center(
                            child: Container(
                              width: 18,
                              height: 2,
                              decoration: BoxDecoration(color: p.text, borderRadius: BorderRadius.circular(2)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class NavigationController extends GetxController {
  static NavigationController get instance => Get.find();

  final selectedIndex = 0.obs;

  void select(int i) => selectedIndex.value = i;

  @override
  void onInit() {
    super.onInit();
    Get.put(SettingsController());
    Get.put(PlanController());
    Get.put(WorkoutController(), permanent: true);
  }

  final screens = const [TodayScreen(), PlanScreen(), ProgressScreen(), SettingsScreen()];
}
