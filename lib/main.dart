import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/services.dart';
import 'app/window_bootstrap_io.dart'
    if (dart.library.js_interop) 'app/window_bootstrap_web.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await Services.boot();

  await setUpDesktopWindow();

  runApp(
    ProviderScope(
      overrides: [servicesProvider.overrideWithValue(services)],
      child: const PosApp(),
    ),
  );
}
