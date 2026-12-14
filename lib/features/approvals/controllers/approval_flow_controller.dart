import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../data/approvals_repository.dart';
import '../domain/models.dart';

/// What the waiting screen shows while the owner decides.
class ApprovalFlowState {
  const ApprovalFlowState({
    this.request,
    this.policy,
    this.secondsLeft = 0,
    this.busy = false,
    this.error,
    this.notRequired = false,
  });

  final ApprovalRequest? request;
  final PosPolicy? policy;
  final int secondsLeft;
  final bool busy;
  final String? error;

  /// The server said this action does not need the owner, so the till carries on alone.
  final bool notRequired;

  bool get isPending => request?.isPending ?? false;
  bool get isApproved => request?.isApproved ?? false;

  ApprovalFlowState copyWith({
    ApprovalRequest? request,
    PosPolicy? policy,
    int? secondsLeft,
    bool? busy,
    String? error,
    bool clearError = false,
    bool? notRequired,
  }) => ApprovalFlowState(
    request: request ?? this.request,
    policy: policy ?? this.policy,
    secondsLeft: secondsLeft ?? this.secondsLeft,
    busy: busy ?? this.busy,
    error: clearError ? null : (error ?? this.error),
    notRequired: notRequired ?? this.notRequired,
  );
}

/// Opens an owner-approval request, polls it every three seconds (the Pusher event is the
/// fast path, the poll is the fallback), and hands back the approval token once the owner
/// says yes. Offline, the caller keeps using the manager PIN.
class ApprovalFlowController extends Notifier<ApprovalFlowState> {
  Timer? _ticker;
  int _ticks = 0;

  @override
  ApprovalFlowState build() {
    ref.onDispose(_stop);
    return const ApprovalFlowState();
  }

  ApprovalsRepository get _repo =>
      ApprovalsRepository(ref.read(servicesProvider).api);

  Future<PosPolicy?> loadPolicy() async {
    try {
      final policy = await _repo.policies();
      state = state.copyWith(policy: policy, clearError: true);
      return policy;
    } on ApiException catch (error) {
      state = state.copyWith(error: error.message);
      return null;
    }
  }

  /// Returns the request the owner has to decide on, or null when the till does not need one.
  Future<ApprovalRequest?> start({
    required String action,
    required num amount,
    int? orderId,
    String? reason,
  }) async {
    _stop();
    state = state.copyWith(busy: true, clearError: true, notRequired: false);

    try {
      final request = await _repo.create(
        action: action,
        amount: amount,
        orderId: orderId,
        reason: reason,
      );

      state = ApprovalFlowState(
        request: request,
        policy: state.policy,
        secondsLeft: _secondsLeft(request),
      );
      _startPolling();
      return request;
    } on ApiException catch (error) {
      // The server refuses to open a request it would not need: the action can go ahead.
      if (error.code == 'approval_not_required') {
        state = state.copyWith(busy: false, notRequired: true, clearError: true);
        return null;
      }
      state = state.copyWith(busy: false, error: error.message);
      return null;
    }
  }

  Future<void> cancel() async {
    final request = state.request;
    _stop();
    if (request == null) return;

    try {
      final cancelled = await _repo.cancel(request.uuid);
      state = state.copyWith(request: cancelled, busy: false, secondsLeft: 0);
    } on ApiException catch (error) {
      state = state.copyWith(error: error.message, busy: false);
    }
  }

  /// The screen can drop the whole flow when the cashier closes it.
  void reset() {
    _stop();
    state = ApprovalFlowState(policy: state.policy);
  }

  void _startPolling() {
    _ticks = 0;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) async {
      _ticks++;
      final request = state.request;
      if (request == null) return;

      state = state.copyWith(secondsLeft: _secondsLeft(request));

      if (state.secondsLeft <= 0 && request.isPending) {
        _stop();
        state = state.copyWith(
          request: ApprovalRequest(
            uuid: request.uuid,
            status: ApprovalStatus.expired,
          ),
        );
        return;
      }

      if (_ticks % 3 == 0) await _poll(request.uuid);
    });
  }

  Future<void> _poll(String uuid) async {
    try {
      final latest = await _repo.show(uuid);
      if (!latest.isPending) _stop();
      state = state.copyWith(
        request: latest,
        busy: false,
        secondsLeft: _secondsLeft(latest),
        clearError: true,
      );
    } on ApiException catch (_) {
      // A dropped poll is not a failed request: the next tick tries again.
    }
  }

  void _stop() {
    _ticker?.cancel();
    _ticker = null;
  }

  int _secondsLeft(ApprovalRequest request) {
    final expires = request.expiresAt;
    if (expires == null) return 0;
    final left = expires.difference(DateTime.now()).inSeconds;
    return left > 0 ? left : 0;
  }
}

final approvalFlowProvider = NotifierProvider<ApprovalFlowController, ApprovalFlowState>(
  ApprovalFlowController.new,
);
