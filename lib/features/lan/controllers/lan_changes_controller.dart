import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/lan/hub_client.dart';
import 'lan_controller.dart';

final lanChangesProvider = NotifierProvider<LanChangesController, int>(LanChangesController.new);

class LanChangesController extends Notifier<int> {
  final _client = HubClient();
  Timer? _timer;
  bool _polling = false;

  @override
  int build() {
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _poll());
    ref.onDispose(() => _timer?.cancel());
    return 0;
  }

  Future<void> _poll() async {
    final lan = ref.read(lanProvider);
    final address = lan.hubAddress;
    if (address == null || _polling) return;
    _polling = true;
    try {
      state = await _client.revision(address, lan.hubToken);
    } catch (_) {
      // The main till is out of reach; the next tick tries again.
    } finally {
      _polling = false;
    }
  }
}

// SUMMARY
// Asks the main till every two seconds how many writes it has passed on and holds that number, so
// the screens refresh tables and orders as soon as any till on the network changes them.
