import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'bootstrap.dart';
import 'utils/logging/logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent));
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  try {
    await AppBootstrap.init();
  } catch (e, st) {
    AppLogger.error('App initialization failed', e, st);
  }

  // Heavier start-up work runs behind the intro instead of in front of it.
  runApp(App(ready: AppBootstrap.warmUp()));
}
