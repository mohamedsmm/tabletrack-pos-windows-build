import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/feedback/app_sound.dart';
import '../../../core/lan/hub_client.dart';
import '../../../core/lan/lan_models.dart';
import '../../lan/controllers/lan_controller.dart';

final callsProvider = NotifierProvider<CallsController, List<IncomingCall>>(CallsController.new);

class CallsController extends Notifier<List<IncomingCall>> {
  final _client = HubClient();
  Timer? _timer;
  int? _after;
  bool _polling = false;

  @override
  List<IncomingCall> build() {
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _poll());
    ref.onDispose(() => _timer?.cancel());
    return const [];
  }

  Future<void> _poll() async {
    final lan = ref.read(lanProvider);
    final config = lan.config;
    final address = switch (config.role) {
      LanRole.hub => 'http://127.0.0.1:$hubHttpPort',
      LanRole.client when lan.hubStatus == 'approved' => config.hubAddress,
      _ => null,
    };
    if (address == null || _polling) return;
    _polling = true;
    try {
      final reply = await _client.calls(address, config.role == LanRole.client ? config.token : null, _after ?? 0);
      final first = _after == null;
      // A restarted main till counts from zero again.
      final restarted = !first && reply.last < _after!;
      _after = restarted ? 0 : reply.last;
      if (first || restarted) return;
      // Only calls still ringing are worth a card.
      final fresh = reply.calls.where((call) => DateTime.now().difference(call.at).inMinutes < 2).toList();
      if (fresh.isEmpty) return;
      state = [...fresh.reversed, ...state].take(3).toList();
      AppSound.play(AppCue.online);
    } catch (_) {
      // The main till is out of reach; the next tick tries again.
    } finally {
      _polling = false;
    }
  }

  void dismiss(int id) => state = [for (final call in state) if (call.id != id) call];
}

// SUMMARY
// Watches the main till every two seconds for calls the restaurant phone reported and keeps
// the latest three on screen with a ring, until the cashier acts on them or dismisses them.
