import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api/api_exception.dart';
import '../core/config/app_config.dart';
import '../core/services.dart';
import '../core/session/session.dart';
import '../core/theme/tokens.dart';

final servicesProvider = Provider<Services>((ref) {
  throw StateError('servicesProvider must be overridden at start-up');
});

/// Session, plus the side effects of changing it: the API client always carries
/// the same tokens the session holds.
class SessionController extends Notifier<Session> {
  @override
  Session build() {
    final services = ref.read(servicesProvider);
    _apply(services.initialSession);
    return services.initialSession;
  }

  void _apply(Session session) {
    final api = ref.read(servicesProvider).api;
    api.baseUrl = session.baseUrl ?? AppConfig.defaultBaseUrl;
    api.userToken = session.userToken;
    api.machineToken = session.machineToken;
    api.workOffline = session.offlineTestMode;
    Palette.useAccent(Color(session.accentColor ?? Palette.brand.toARGB32()), dark: session.themeDark);
    Motion.calm = session.calmMotion;
  }

  Future<void> update(Session next) async {
    final services = ref.read(servicesProvider);
    if (next.branchId != null) await services.db.keepBranch('${next.restaurantId}:${next.branchId}');
    _apply(next);
    await services.sessionStore.save(next);
    state = next;
  }

  Future<void> signOut() async {
    // Frees this person for another till; the device keeps its token for an offline unlock.
    if (state.isSignedIn) unawaited(ref.read(servicesProvider).api.post('/auth/logout').catchError((_) => null));
    await update(state.copyWith(clearUser: true));
  }

  // Back to the activation screen; the device id stays, so the dashboard reuses its row.
  Future<void> deactivate() async {
    await update(state.copyWith(clearUser: true, machineToken: ''));
  }

  Future<void> setTheme(bool dark) => update(state.copyWith(themeDark: dark));
}

final sessionProvider = NotifierProvider<SessionController, Session>(
  SessionController.new,
);

/// Whether the last request reached the server.
class ConnectivityController extends Notifier<bool> {
  @override
  bool build() => true;

  void report({required bool online}) {
    if (state != online) state = online;
  }

  void markOnline() => report(online: true);

  void markOffline() => report(online: false);
}

final connectivityProvider = NotifierProvider<ConnectivityController, bool>(
  ConnectivityController.new,
);

/// A short-lived banner message shown at the top of a screen.
class Notice {
  const Notice(this.message, {this.isError = false, this.isSuccess = false});

  final String message;
  final bool isError;
  final bool isSuccess;
}

class NoticeController extends Notifier<Notice?> {
  Timer? _timer;

  @override
  Notice? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void show(String message, {bool isError = false, bool isSuccess = false}) {
    state = Notice(message, isError: isError, isSuccess: isSuccess);
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 4), () => state = null);
  }

  void clear() => state = null;
}

final noticeProvider = NotifierProvider<NoticeController, Notice?>(
  NoticeController.new,
);

/// Turns any exception into something the cashier can read.
String readableError(Object error) {
  if (error is ApiException) return error.displayMessage;
  return 'حدث خطأ غير متوقع. حاول مرة أخرى.';
}

Palette paletteFor(bool dark) => dark ? Palette.dark : Palette.light;

// SUMMARY
// The app-wide providers: the device's services, the session with its tokens (signing a person
// out also tells the server they left this till), and whether the server was last reachable.
