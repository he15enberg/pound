import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pound/navigation_menu.dart';
import 'package:pound/utils/theme/theme.dart';

class PoundApp extends StatelessWidget {
  const PoundApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Pound',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const NavigationMenu(),
    );
  }
}
