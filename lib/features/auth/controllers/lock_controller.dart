import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/diag/trace.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/money.dart';
import '../../shift/data/shift_repository.dart';
import '../data/auth_repository.dart';
import '../data/staff_credentials_store.dart';
import '../domain/lock_state.dart';
import '../domain/models.dart';
export '../domain/lock_state.dart';


/// Drives the lock screen: the staff list, the PIN pad, the online and offline
/// doors, and the shift that must open before the till appears.
class LockController extends Notifier<LockScreenState> {
  Timer? _clock;

  @override
  LockScreenState build() {
    final session = ref.read(sessionProvider);
    _clock = Timer.periodic(const Duration(seconds: 20), (_) {
      state = state.copyWith(now: DateTime.now());
    });
    ref.onDispose(() => _clock?.cancel());
    ref.read(servicesProvider).api.onUnauthorized = _signedOutByServer;
    final initial = LockScreenState(
      now: DateTime.now(),
      branchName: session.branchName,
      restaurantName: session.restaurantName,
      deviceName: session.machineAlias,
    );
    Future.microtask(load);
    return initial;
  }

  // The server drops this till's token when the same person signs in on another one after this one went quiet.
  void _signedOutByServer() {
    if (!ref.read(sessionProvider).isSignedIn) return;
    unawaited(ref.read(sessionProvider.notifier).signOut());
    state = state.copyWith(
      awaitingShift: false,
      error: 'انتهت جلستك على هذا الجهاز، وقد يكون حسابك فُتح على جهاز آخر. سجّل الدخول من جديد.',
    );
  }

  AuthRepository get _auth => AuthRepository(ref.read(servicesProvider).api);

  StaffCredentialsStore get _staff {
    final services = ref.read(servicesProvider);
    // The browser cannot open the drift database yet, so the staff rows live in
    // localStorage there; on Windows/Android they stay in the local database.
    return StaffCredentialsStore(
      services.db,
      secure: kIsWeb ? services.secure : null,
    );
  }

  Future<void> load() async {
    state = state.copyWith(loading: true, clearError: true);
    // Staff who signed in here before show at once; the server's list replaces them when it answers.
    final known = await _staff.all();
    if (known.isNotEmpty && state.users.isEmpty) {
      state = state.copyWith(
        users: [for (final row in known) PinUser(id: row.userId, name: row.name)],
        loading: false,
      );
    }
    try {
      final users = await _auth.pinUsers();
      ref.read(connectivityProvider.notifier).markOnline();
      state = state.copyWith(users: users, loading: false, offline: false);
    } on ApiException catch (error) {
      if (error.isOffline) {
        // Offline: only staff who signed in on this device before can open it.
        final stored = await _staff.all();
        ref.read(connectivityProvider.notifier).markOffline();
        state = state.copyWith(
          users: [
            for (final row in stored)
              PinUser(id: row.userId, name: row.name),
          ],
          loading: false,
          offline: true,
        );
      } else {
        // A device that is not activated cannot list staff at all. Say that
        // instead of showing an empty list the cashier cannot act on.
        final notActivated = error.statusCode == 401 &&
            error.message.toLowerCase().contains('not activated');
        state = state.copyWith(
          loading: false,
          needsActivation: notActivated,
          error: notActivated
              ? 'الجهاز غير مفعّل. اكتب كود التفعيل من لوحة التحكم ← إعدادات الأجهزة.'
              : error.displayMessage,
        );
      }
    }
  }

  void select(PinUser user) => state = state.copyWith(
        selected: user,
        pin: '',
        attempts: 0,
        clearError: true,
      );

  void deselect() => state = state.copyWith(clearSelection: true, pin: '', clearError: true);

  void append(String digit) {
    if (state.pin.length >= 6) return;
    state = state.copyWith(pin: state.pin + digit, clearError: true);
  }

  void backspace() {
    if (state.pin.isEmpty) return;
    state = state.copyWith(pin: state.pin.substring(0, state.pin.length - 1));
  }

  void clearPin() => state = state.copyWith(pin: '');

  void setOpeningAmount(Money amount) => state = state.copyWith(openingAmount: amount);

  /// Online the server decides; offline the stored hash does.
  Future<bool> submitPin() async {
    final user = state.selected;
    if (user == null || state.pin.length < 4) return false;
    final services = ref.read(servicesProvider);
    state = state.copyWith(loading: true, clearError: true);
    try {
      // Every await here is bounded: a storage or network call that never
      // returns used to leave the screen on «جارٍ التحقق…» for ever.
      trace('pin-login start');
      final signed = await _auth
          .pinLogin(userId: user.id, pin: state.pin)
          .timeout(const Duration(seconds: 20));
      trace('pin-login done token=${signed.token.isEmpty ? 'empty' : 'present'}');
      final session = ref.read(sessionProvider);
      final machineId = session.machinePublicId ?? services.deviceId;
      trace('hashPin start');
      final hash = await StaffCredentialsStore.hashPin(
        pin: state.pin,
        machinePublicId: machineId,
        userId: user.id,
      );
      trace('staff save start');
      await _staff
          .save(
            userId: user.id,
            name: user.name,
            token: signed.token,
            pinHash: hash,
          )
          .timeout(const Duration(seconds: 12));
      trace('staff save done');
      await _completeSignIn(signed, user.name)
          .timeout(const Duration(seconds: 30));
      trace('completeSignIn done');
      return true;
    } on ApiException catch (error) {
      if (error.isOffline) {
        return _offlineUnlock();
      }
      state = state.copyWith(
        loading: false,
        pin: '',
        attempts: state.attempts + 1,
        error: error.displayMessage,
      );
      return false;
    } catch (error) {
      // Anything that is not an ApiException (a storage timeout, a plugin that
      // is missing on this platform) still has to end the spinner and show a
      // retry, never hang.
      debugPrint('sign-in failed: $error');
      state = state.copyWith(
        loading: false,
        pin: '',
        error: 'تعذّر إكمال الدخول. حاول مرة أخرى.',
      );
      return false;
    }
  }

  Future<bool> _offlineUnlock() async {
    final user = state.selected;
    if (user == null) return false;
    final services = ref.read(servicesProvider);
    final session = ref.read(sessionProvider);
    final stored = await _staff.byUser(user.id);
    if (stored == null) {
      state = state.copyWith(
        loading: false,
        offline: true,
        pin: '',
        error: 'لم يدخل هذا الموظف على هذا الجهاز من قبل. يلزم اتصال بالإنترنت في المرة الأولى.',
      );
      return false;
    }
    if (stored.locked) {
      state = state.copyWith(
        loading: false,
        pin: '',
        error: 'أُغلق دخول الموظف بعد 5 محاولات خاطئة. اتصل بالإنترنت للمتابعة.',
      );
      return false;
    }
    final hash = await StaffCredentialsStore.hashPin(
      pin: state.pin,
      machinePublicId: session.machinePublicId ?? services.deviceId,
      userId: user.id,
    );
    if (hash != stored.pinHash) {
      final attempts = await _staff.registerFailure(user.id);
      state = state.copyWith(
        loading: false,
        pin: '',
        attempts: attempts,
        offline: true,
        error: attempts >= 5
            ? 'قفلنا هذا الموظف لحد ما يرجع الإنترنت.'
            : 'الرقم السري غير صحيح. متبقٍ ${5 - attempts} محاولات.',
      );
      return false;
    }
    await _staff.resetFailures(user.id);
    await _completeSignIn(
      SignedInUser(id: user.id, name: stored.name, token: stored.token),
      stored.name,
    );
    return true;
  }

  Future<bool> loginWithPassword({required String email, required String password}) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final signed = await _auth.passwordLogin(email: email, password: password);
      await _completeSignIn(signed, signed.name);
      return true;
    } on ApiException catch (error) {
      state = state.copyWith(loading: false, error: error.displayMessage);
      ref.read(connectivityProvider.notifier).report(online: !error.isOffline);
      return false;
    }
  }

  Future<void> _completeSignIn(SignedInUser signed, String name) async {
    final services = ref.read(servicesProvider);
    // The token from pin-login has to be on the client before anything else
    // runs: /platform/config was going out with no Authorization at all and
    // came back 401, which kept the till from loading the menu.
    services.api.userToken = signed.token;
    trace('api user token set');
    final permissions = signed.permissions.isNotEmpty
        ? (roles: signed.roles, permissions: signed.permissions)
        : await _cachedPermissions(signed.id);
    final session = ref.read(sessionProvider).copyWith(
          userToken: signed.token,
          userId: signed.id,
          userName: name,
          userEmail: signed.email,
          roles: permissions?.roles ?? signed.roles,
          permissions: permissions?.permissions ?? const [],
        );
    trace('session update start');
    await ref
        .read(sessionProvider.notifier)
        .update(session)
        .timeout(const Duration(seconds: 12));
    trace('session update done');

    // The restaurant header and the permission list are decoration for the
    // till, and /platform/config has answered in tens of seconds. The cashier
    // gets the sale screen now; these fill in behind them.
    unawaited(_loadHeaderContext());
    unawaited(_loadPermissions(signed.id));

    // A shift must be open before the till can sell.
    try {
      trace('shift session start');
      final active = await ShiftRepository(services.api, services.sync, KvCache(services.db))
          .quickActiveSession()
          .timeout(const Duration(seconds: 12));
      trace('shift session done active=${active?.id}');
      state = state.copyWith(
        loading: false,
        awaitingShift: active == null,
        now: DateTime.now(),
      );
    } catch (_) {
      state = state.copyWith(loading: false, awaitingShift: false);
    }
  }

  /// Fills the header names, timezone and currency after the till is already
  /// open. Every step is optional and bounded.
  Future<void> _loadHeaderContext() async {
    try {
      trace('config start');
      final config = await _auth.config().timeout(const Duration(seconds: 30));
      trace('config done');
      final restaurant =
          config['restaurant'] is Map ? config['restaurant'] as Map : const {};
      final branch = config['branch'] is Map ? config['branch'] as Map : const {};
      final session = ref.read(sessionProvider).copyWith(
            restaurantName: (restaurant['name'] ?? restaurant['restaurant_name'])
                    ?.toString() ??
                ref.read(sessionProvider).restaurantName,
            branchName:
                (branch['name'] ?? branch['branch_name'])?.toString() ??
                    ref.read(sessionProvider).branchName,
            timezone: branch['timezone']?.toString() ??
                ref.read(sessionProvider).timezone,
            currency: restaurant['currency']?.toString() ??
                ref.read(sessionProvider).currency,
          );
      await ref.read(sessionProvider.notifier).update(session);
      ref.read(connectivityProvider.notifier).markOnline();
    } catch (error) {
      trace('header context failed: $error');
    }
  }

  // Kept per staff member, so one person's list is never handed to the next one on this device.
  String _permissionsKey(int? userId) => 'platform.permissions.$userId';

  Future<({List<String> roles, List<String> permissions})?> _cachedPermissions(int? userId) async {
    final cached = await KvCache(ref.read(servicesProvider).db).read(_permissionsKey(userId));
    final list = cached is Map ? cached['permissions'] : null;
    if (list is! List || list.isEmpty) return null;
    final roles = cached['roles'];
    return (
      roles: [if (roles is List) for (final role in roles) '$role'],
      permissions: [for (final permission in list) '$permission'],
    );
  }

  /// Refreshes the signed-in staff member's permissions on its own, so a slow
  /// /platform/config can no longer leave the till with none.
  Future<void> _loadPermissions(int? userId) async {
    try {
      trace('permissions start');
      final perms = await _auth.permissions().timeout(const Duration(seconds: 30));
      trace('permissions done');
      // Unreadable: the list from sign-in or the last one for this person stands.
      if (perms == null) return;
      if (ref.read(sessionProvider).userId != userId) return;
      await KvCache(ref.read(servicesProvider).db).write(_permissionsKey(userId), {
        'roles': perms.roles,
        'permissions': perms.permissions,
      });
      await ref.read(sessionProvider.notifier).update(
            ref.read(sessionProvider).copyWith(roles: perms.roles, permissions: perms.permissions),
          );
      ref.read(connectivityProvider.notifier).markOnline();
    } catch (error) {
      trace('permissions failed: $error');
    }
  }

  Future<bool> openShift() async {
    final services = ref.read(servicesProvider);
    state = state.copyWith(loading: true, clearError: true);
    try {
      await ShiftRepository(services.api, services.sync, KvCache(services.db))
          .open(openingBalance: state.openingAmount);
      // The gate listens to this state; setting awaitingShift here is what
      // clears it. Reading shiftGateProvider from here would close a cycle
      // (gate -> lockProvider -> gate) and Riverpod throws.
      state = state.copyWith(loading: false, awaitingShift: false);
      return true;
    } on ApiException catch (error) {
      state = state.copyWith(loading: false, error: error.displayMessage);
      return false;
    }
  }
}

final lockProvider = NotifierProvider<LockController, LockScreenState>(LockController.new);

/// True while a signed-in cashier still has to open a shift. The root gate
/// keeps the lock screen up until it clears.
class ShiftGateController extends Notifier<bool> {
  @override
  bool build() {
    ref.listen<LockScreenState>(lockProvider, (previous, next) {
      if (next.awaitingShift != state) state = next.awaitingShift;
    });
    return false;
  }

  void set(bool value) => state = value;
}

final shiftGateProvider = NotifierProvider<ShiftGateController, bool>(ShiftGateController.new);

// SUMMARY
// The lock screen's logic: the staff list, the PIN pad with its online and offline doors, the
// shift that must open before the till appears, and the return here when the server ends a sign-in.
