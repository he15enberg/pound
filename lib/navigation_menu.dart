import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pound/features/exercise_library/screens/exercise_library_screen.dart';
import 'package:pound/features/history/screens/history_screen.dart';
import 'package:pound/features/home/screens/home_screen.dart';
import 'package:pound/features/profile/screens/profile_screen.dart';

class NavigationController extends GetxController {
  final selectedIndex = 0.obs;
  void changeIndex(int index) => selectedIndex.value = index;
}

/// Bottom-nav shell: Home / Body / History / Profile — matches the tab set
/// already validated in ui-concepts.html. Routines and active workout
/// sessions are reached by pushing a route from Home, not their own tab.
class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NavigationController());

    final screens = const [
      HomeScreen(),
      ExerciseLibraryScreen(),
      HistoryScreen(),
      ProfileScreen(),
    ];

    return Obx(
      () => Scaffold(
        body: IndexedStack(index: controller.selectedIndex.value, children: screens),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: controller.selectedIndex.value,
          onTap: controller.changeIndex,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.accessibility_new_outlined), label: 'Body'),
            BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
