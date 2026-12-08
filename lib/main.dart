import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/services.dart';
import 'app/window_bootstrap_io.dart'
    if (dart.library.js_interop) 'app/window_bootstrap_web.dart';

Future<void> main() async {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      // Nothing in the start-up path may swallow an exception silently: on the
      // web build a swallowed one is a screen that spins for ever.
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        debugPrint('FLUTTER ERROR: ${details.exceptionAsString()}');
      };

      Services services;
      try {
        services = await Services.boot().timeout(const Duration(seconds: 30));
      } catch (error, stack) {
        debugPrint('boot failed: $error\n$stack');
        runApp(_BootFailure(error: error));
        return;
      }

      await setUpDesktopWindow();

      runApp(
        ProviderScope(
          overrides: [servicesProvider.overrideWithValue(services)],
          child: const PosApp(),
        ),
      );
    },
    (error, stack) => debugPrint('UNCAUGHT: $error\n$stack'),
  );
}

/// Shown only when the object graph itself could not be built. Without it the
/// window stays white with no way forward.
class _BootFailure extends StatelessWidget {
  const _BootFailure({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: const Color(0xFF101013),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'التطبيق مش قادر يبدأ.',
                    style: TextStyle(
                      color: Color(0xFFF2F2F5),
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'قفل التطبيق وافتحه تاني. لو المشكلة فضلت، ابعت الرسالة دي للدعم.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFA5A5B0), fontSize: 14),
                  ),
                  const SizedBox(height: 18),
                  SelectableText(
                    '$error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF7A7A86),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
