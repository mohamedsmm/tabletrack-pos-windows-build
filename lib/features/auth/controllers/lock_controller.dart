import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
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
    final initial = LockScreenState(
      now: DateTime.now(),
      branchName: session.branchName,
      restaurantName: session.restaurantName,
      deviceName: session.machineAlias,
    );
    Future.microtask(load);
    return initial;
  }

  AuthRepository get _auth => AuthRepository(ref.read(servicesProvider).api);

  StaffCredentialsStore get _staff =>
      StaffCredentialsStore(ref.read(servicesProvider).db);

  Future<void> load() async {
    state = state.copyWith(loading: true, clearError: true);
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
        state = state.copyWith(loading: false, error: error.displayMessage);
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
      final signed = await _auth.pinLogin(userId: user.id, pin: state.pin);
      final session = ref.read(sessionProvider);
      final machineId = session.machinePublicId ?? services.deviceId;
      final hash = await StaffCredentialsStore.hashPin(
        pin: state.pin,
        machinePublicId: machineId,
        userId: user.id,
      );
      await _staff.save(
        userId: user.id,
        name: user.name,
        token: signed.token,
        pinHash: hash,
      );
      await _completeSignIn(signed, user.name);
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
        error: 'هذا الموظف لم يدخل على هذا الجهاز قبل كده. لازم إنترنت أول مرة.',
      );
      return false;
    }
    if (stored.locked) {
      state = state.copyWith(
        loading: false,
        pin: '',
        error: 'الموظف مقفول بعد 5 محاولات غلط. وصّل الإنترنت.',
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
            : 'الرقم السري غلط. باقي ${5 - attempts} محاولات.',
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
    var permissions = signed.permissions;
    var roles = signed.roles;
    String? restaurantName = ref.read(sessionProvider).restaurantName;
    String? branchName = ref.read(sessionProvider).branchName;
    String? timezone = ref.read(sessionProvider).timezone;
    String? currency = ref.read(sessionProvider).currency;

    try {
      final config = await _auth.config();
      final restaurant = config['restaurant'] is Map ? config['restaurant'] as Map : const {};
      final branch = config['branch'] is Map ? config['branch'] as Map : const {};
      restaurantName = (restaurant['name'] ?? restaurant['restaurant_name'])?.toString() ??
          restaurantName;
      branchName = (branch['name'] ?? branch['branch_name'])?.toString() ?? branchName;
      timezone = branch['timezone']?.toString() ?? timezone;
      currency = restaurant['currency']?.toString() ?? currency;
      final perms = await _auth.permissions();
      permissions = perms.permissions;
      roles = perms.roles;
      ref.read(connectivityProvider.notifier).markOnline();
    } catch (_) {
      // Config is a nicety here; the session still opens.
    }

    final session = ref.read(sessionProvider).copyWith(
          userToken: signed.token,
          userId: signed.id,
          userName: name,
          userEmail: signed.email,
          roles: roles,
          permissions: permissions,
          restaurantName: restaurantName,
          branchName: branchName,
          timezone: timezone,
          currency: currency,
        );
    await ref.read(sessionProvider.notifier).update(session);

    // A shift must be open before the till can sell.
    try {
      final active = await ShiftRepository(services.api).activeSession();
      state = state.copyWith(
        loading: false,
        awaitingShift: active == null,
        now: DateTime.now(),
      );
    } catch (_) {
      state = state.copyWith(loading: false, awaitingShift: false);
    }
  }

  Future<bool> openShift() async {
    final services = ref.read(servicesProvider);
    state = state.copyWith(loading: true, clearError: true);
    try {
      await ShiftRepository(services.api)
          .open(openingBalance: state.openingAmount);
      state = state.copyWith(loading: false, awaitingShift: false);
      ref.read(shiftGateProvider.notifier).set(false);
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
