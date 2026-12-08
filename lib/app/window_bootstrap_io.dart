import 'package:flutter/material.dart';
import 'package:window_manager/legacy.dart';

/// Desktop only: size the window before the first frame.
Future<void> setUpDesktopWindow() async {
  await windowManager.ensureInitialized();
  const options = WindowOptions(
    size: Size(1440, 900),
    minimumSize: Size(1280, 800),
    center: true,
    title: 'كاشير المطاعم',
  );
  await windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.show();
    await windowManager.focus();
  });
}
