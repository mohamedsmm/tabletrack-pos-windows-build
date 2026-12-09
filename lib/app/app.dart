import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/tokens.dart';
import '../features/activation/ui/activate_screen.dart';
import '../features/auth/controllers/lock_controller.dart';
import '../features/auth/ui/lock_screen.dart';
import '../features/lan/controllers/lan_controller.dart';
import '../features/license/controllers/license_gate.dart';
import '../features/license/ui/license_blocked_screen.dart';
import 'home_shell.dart';
import 'providers.dart';

class PosApp extends ConsumerWidget {
  const PosApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final palette = session.themeDark ? Palette.dark : Palette.light;
    // The restaurant's own accent when its settings carry one; the program's
    // default when they do not.
    final accent = accentFromHex(session.accentHex) ?? Palette.accent;

    return MaterialApp(
      title: 'كاشير المطاعم',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(palette, accent: accent),
      locale: const Locale('ar', 'EG'),
      supportedLocales: const [Locale('ar', 'EG'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery.withClampedTextScaling(
          minScaleFactor: 1,
          maxScaleFactor: 1.15,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
      home: const RootGate(),
    );
  }
}

/// Decides which door the app opens on: install, activate, lock, or the till.
class RootGate extends ConsumerWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    // Started with the app, so the main till serves the others even on the lock screen.
    ref.watch(lanProvider.select((state) => state.config.role));
    if (!session.isActivated) {
      return const ActivateScreen();
    }
    final shiftPending = ref.watch(shiftGateProvider);
    if (!session.isSignedIn || shiftPending) {
      return const LockScreen();
    }
    final blocked = ref.watch(licenseGateProvider).value;
    if (blocked != null) return LicenseBlockedScreen(reason: blocked);
    return const HomeShell();
  }
}
