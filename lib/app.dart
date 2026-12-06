import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'data/services/settings_service.dart';
import 'features/intro/widgets/intro_gate.dart';
import 'navigation_menu.dart';
import 'utils/constants/text_strings.dart';
import 'utils/theme/theme.dart';

class App extends StatelessWidget {
  const App({super.key, this.ready});

  /// Start-up work the intro waits for before revealing the app.
  final Future<void>? ready;

  @override
  Widget build(BuildContext context) {
    // If startup failed the settings service is missing; follow the system theme.
    if (!Get.isRegistered<SettingsService>()) return _app(ThemeMode.system);
    final s = SettingsService.instance.settings;
    return Obx(() => _app(themeModeOf(s.value.themeMode)));
  }

  static ThemeMode themeModeOf(String v) => switch (v) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  Widget _app(ThemeMode mode) => GetMaterialApp(
    title: AppTexts.appName,
    themeMode: mode,
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    debugShowCheckedModeBanner: false,
    home: IntroGate(ready: ready, child: const NavigationMenu()),
  );
}
