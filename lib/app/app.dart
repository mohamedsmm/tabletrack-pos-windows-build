import 'dart:async';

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
    // The brand colour is read straight from Palette, so every screen is rebuilt in place when it changes.
    ref.listen(sessionProvider.select((s) => s.accentColor), (_, _) => WidgetsBinding.instance.reassembleApplication());

    return MaterialApp(
      title: 'iCodet POS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(palette),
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
          minScaleFactor: session.largeText ? 1.12 : 1,
          maxScaleFactor: session.largeText ? 1.25 : 1.15,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
      home: const BootGate(),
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

/// The first thing on screen while the till wakes up: the site's mark and
/// wordmark on the site's paper, then the door the device actually opens on.
class BootGate extends StatefulWidget {
  const BootGate({super.key});

  @override
  State<BootGate> createState() => _BootGateState();
}

class _BootGateState extends State<BootGate> {
  bool _ready = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Motion.calm ? Duration.zero : const Duration(milliseconds: 260),
      child: _ready ? const RootGate() : const BrandSplash(),
    );
  }
}

/// Mark, wordmark and a honey rule, drawn the way the site draws them. No
/// headline and no spacing borrowed from the marketing page: a cashier sees
/// this for half a second and wants their screen.
class BrandSplash extends StatelessWidget {
  const BrandSplash({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final wordmark = TextStyle(
      fontFamily: T.family,
      fontSize: 26,
      fontWeight: FontWeight.w700,
      color: p.t1,
      height: 1.1,
    );
    return ColoredBox(
      color: p.bg,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/icon/app.png', width: 92, height: 92),
            const SizedBox(height: 20),
            RichText(
              textDirection: TextDirection.ltr,
              text: TextSpan(
                children: [
                  TextSpan(text: 'iCodet ', style: wordmark),
                  TextSpan(
                    text: 'POS',
                    style: wordmark.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  TextSpan(
                    text: '.',
                    style: wordmark.copyWith(
                      fontWeight: FontWeight.w800,
                      color: Palette.amber,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: 64,
              height: 3,
              decoration: BoxDecoration(
                color: Palette.amber,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
