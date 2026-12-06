import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import 'features/plan/screens/plan_screen.dart';
import 'features/progress/screens/progress_screen.dart';
import 'features/settings/controllers/settings_controller.dart';
import 'features/settings/screens/settings_screen.dart';
import 'features/today/screens/today_screen.dart';
import 'utils/constants/text_strings.dart';

/// Bottom tab bar: Today, Plan, Progress, Settings.
class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NavigationController());
    return Scaffold(
      body: Obx(() => IndexedStack(index: controller.selectedIndex.value, children: controller.screens)),
      bottomNavigationBar: Obx(
        () => NavigationBar(
          selectedIndex: controller.selectedIndex.value,
          onDestinationSelected: (i) => controller.selectedIndex.value = i,
          destinations: const [
            NavigationDestination(icon: Icon(Iconsax.flash_1), label: AppTexts.tabToday),
            NavigationDestination(icon: Icon(Iconsax.calendar_1), label: AppTexts.tabPlan),
            NavigationDestination(icon: Icon(Iconsax.chart_2), label: AppTexts.tabProgress),
            NavigationDestination(icon: Icon(Iconsax.setting_2), label: AppTexts.tabSettings),
          ],
        ),
      ),
    );
  }
}

class NavigationController extends GetxController {
  static NavigationController get instance => Get.find();

  final selectedIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    Get.put(SettingsController());
  }

  final screens = const [TodayScreen(), PlanScreen(), ProgressScreen(), SettingsScreen()];
}
