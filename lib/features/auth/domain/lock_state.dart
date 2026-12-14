import '../../../core/money.dart';
import 'models.dart';

class LockScreenState {
  const LockScreenState({
    this.users = const [],
    this.loading = false,
    this.error,
    this.selected,
    this.pin = '',
    this.attempts = 0,
    this.offline = false,
    this.awaitingShift = false,
    this.needsActivation = false,
    this.openingAmount = Money.zero,
    this.branchName,
    this.restaurantName,
    this.deviceName,
    this.now,
    this.lastSyncLabel = 'منذ دقيقة',
  });

  final List<PinUser> users;
  final bool loading;
  final String? error;
  final PinUser? selected;
  final String pin;
  final int attempts;
  final bool offline;
  final bool awaitingShift;
  final bool needsActivation;
  final Money openingAmount;
  final String? branchName;
  final String? restaurantName;
  final String? deviceName;
  final DateTime? now;
  final String lastSyncLabel;

  LockScreenState copyWith({
    List<PinUser>? users,
    bool? loading,
    String? error,
    PinUser? selected,
    String? pin,
    int? attempts,
    bool? offline,
    bool? awaitingShift,
    bool? needsActivation,
    Money? openingAmount,
    String? branchName,
    String? restaurantName,
    String? deviceName,
    DateTime? now,
    bool clearError = false,
    bool clearSelection = false,
  }) =>
      LockScreenState(
        users: users ?? this.users,
        loading: loading ?? this.loading,
        error: clearError ? null : (error ?? this.error),
        selected: clearSelection ? null : (selected ?? this.selected),
        pin: pin ?? this.pin,
        attempts: attempts ?? this.attempts,
        offline: offline ?? this.offline,
        awaitingShift: awaitingShift ?? this.awaitingShift,
        needsActivation: needsActivation ?? this.needsActivation,
        openingAmount: openingAmount ?? this.openingAmount,
        branchName: branchName ?? this.branchName,
        restaurantName: restaurantName ?? this.restaurantName,
        deviceName: deviceName ?? this.deviceName,
        now: now ?? this.now,
        lastSyncLabel: lastSyncLabel,
      );
}
