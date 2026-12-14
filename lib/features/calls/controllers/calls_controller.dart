import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/feedback/app_sound.dart';
import '../../../core/json.dart';
import '../../../core/lan/hub_client.dart';
import '../../../core/lan/lan_models.dart';
import '../../lan/controllers/lan_controller.dart';

final callsProvider = NotifierProvider<CallsController, List<IncomingCall>>(CallsController.new);

class CallsController extends Notifier<List<IncomingCall>> {
  final _client = HubClient();
  final _closed = <IncomingCall>[];
  Timer? _lanTimer;
  Timer? _serverTimer;
  int? _after;
  int? _serverAfter;
  bool _lanPolling = false;
  bool _serverPolling = false;
  bool? _branchHasPhones;
  DateTime? _phonesCheckedAt;

  @override
  List<IncomingCall> build() {
    _lanTimer = Timer.periodic(const Duration(seconds: 2), (_) => _pollLan());
    _serverTimer = Timer.periodic(const Duration(seconds: 3), (_) => _pollServer());
    ref.onDispose(() {
      _lanTimer?.cancel();
      _serverTimer?.cancel();
    });
    return const [];
  }

  Future<void> _pollLan() async {
    final lan = ref.read(lanProvider);
    final address = lan.hubAddress;
    if (address == null || _lanPolling) return;
    _lanPolling = true;
    try {
      final reply = await _client.calls(address, lan.hubToken, _after ?? 0);
      final first = _after == null;
      // A restarted main till counts from zero again.
      final restarted = !first && reply.last < _after!;
      _after = restarted ? 0 : reply.last;
      if (first || restarted) return;
      _show(reply.calls);
    } catch (_) {
      // The main till is out of reach; the next tick tries again.
    } finally {
      _lanPolling = false;
    }
  }

  // Calls the phone sent over mobile data reach the till only through the server.
  Future<void> _pollServer() async {
    if (_serverPolling || !ref.read(sessionProvider).isSignedIn) return;
    final api = ref.read(servicesProvider).api;
    if (api.workOffline) return;
    _serverPolling = true;
    try {
      if (!await _branchHasPhonesNow()) return;
      final data = asMap(await api.get(
        '/pos/calls/recent',
        query: {'after': _serverAfter ?? 0},
        signOutOn401: false,
      ));
      final calls = asMapList(data['calls']).map(IncomingCall.fromServer).toList();
      final first = _serverAfter == null;
      if (calls.isNotEmpty) _serverAfter = calls.last.serverId;
      _serverAfter ??= 0;
      // The first read only learns where the list stands, like the main till's.
      if (!first) _show(calls);
    } on ApiException {
      // Offline or refused; the next tick tries again.
    } finally {
      _serverPolling = false;
    }
  }

  // Branches without a restaurant phone never ask for calls, so most tills cost the server nothing.
  Future<bool> _branchHasPhonesNow() async {
    final checked = _phonesCheckedAt;
    if (_branchHasPhones != null && checked != null && DateTime.now().difference(checked).inMinutes < 5) {
      return _branchHasPhones!;
    }
    final data = asMap(await ref.read(servicesProvider).api.get('/pos/call-phones', signOutOn401: false));
    _branchHasPhones = asMapList(data['phones']).isNotEmpty;
    _phonesCheckedAt = DateTime.now();
    return _branchHasPhones!;
  }

  void _show(List<IncomingCall> calls) {
    var shown = state;
    var rang = false;
    for (final call in calls) {
      // Only calls still ringing are worth a card, and a card closed here stays closed.
      if (DateTime.now().difference(call.at).inMinutes >= 2) continue;
      if (_closed.any((closed) => sameCall(closed, call))) continue;
      final next = showCall(shown, call);
      shown = next.calls;
      rang = rang || next.isNew;
    }
    state = shown;
    if (rang) AppSound.play(AppCue.online);
  }

  void dismiss(IncomingCall call) {
    _closed
      ..removeWhere((closed) => DateTime.now().difference(closed.at).inMinutes >= 3)
      ..add(call);
    state = [for (final shown in state) if (!sameCall(shown, call)) shown];
  }

  // Claims the call for this cashier so the owner's report knows who took it.
  Future<void> take(IncomingCall call) async {
    final id = call.serverId;
    if (id == null) return;
    try {
      await ref.read(servicesProvider).api.post('/pos/calls/$id/handle');
    } on ApiException {
      // The order matters more than the report; a failed claim never blocks it.
    }
  }
}

// Adds a call to the cards on screen, or folds it into the card already showing it.
({List<IncomingCall> calls, bool isNew}) showCall(List<IncomingCall> shown, IncomingCall call) {
  final index = shown.indexWhere((card) => sameCall(card, call));
  if (index < 0) return (calls: [call, ...shown].take(3).toList(), isNew: true);
  final merged = shown[index].copyWith(serverId: call.serverId, handledBy: call.handledBy);
  return (calls: [...shown]..[index] = merged, isNew: false);
}

bool sameCall(IncomingCall a, IncomingCall b) {
  if (a.callId != null && b.callId != null) return a.callId == b.callId;
  // An older phone sends no call id: the same number within two minutes is the same call.
  return a.number == b.number && a.at.difference(b.at).inSeconds.abs() < 120;
}

// SUMMARY
// Watches the main till every two seconds and the server every three for calls the restaurant phone
// reported, shows each call once even when it arrives both ways, keeps the latest three on screen with
// a ring until the cashier acts on them or dismisses them, and claims a call for the cashier who takes it.
