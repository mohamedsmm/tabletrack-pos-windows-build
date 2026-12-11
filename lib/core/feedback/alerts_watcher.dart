import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/orders/controllers/providers.dart';
import '../../features/platforms/controllers/providers.dart';
import '../../features/platforms/domain/models.dart';
import 'app_sound.dart';

final Set<int> _seenOnline = <int>{};
bool _onlinePrimed = false;

/// «صوت عند وصول طلب أونلاين»: fires only when an online order the cashier has
/// not seen before appears in the orders list. A refresh with the same orders
/// stays silent, and nothing is invented: the cue follows `PosOrder.isOnline`.
void watchOnlineOrders(WidgetRef ref) {
  ref.listen(ordersProvider, (previous, next) {
    final page = next.value;
    if (page == null) return;
    final online = <int>{
      for (final order in page.orders)
        if (order.isOnline) order.id,
    };
    if (_onlinePrimed && online.difference(_seenOnline).isNotEmpty) {
      AppSound.play(AppCue.online);
    }
    _seenOnline
      ..clear()
      ..addAll(online);
    _onlinePrimed = true;
  });
}

final Set<int> _seenReady = <int>{};
bool _readyPrimed = false;

/// «صوت عند جاهزية طلب في المطبخ»: fires when a ticket on the kitchen board
/// turns ready. The first load only records what is already ready.
void watchKitchenReady(WidgetRef ref) {
  ref.listen(kitchenProvider, (previous, next) {
    final tickets = next.value;
    if (tickets == null) return;
    final ready = <int>{
      for (final ticket in tickets)
        if (ticket.isReady) ticket.id,
    };
    if (_readyPrimed && ready.difference(_seenReady).isNotEmpty) {
      AppSound.play(AppCue.ready);
    }
    _seenReady
      ..clear()
      ..addAll(ready);
    _readyPrimed = true;
  });
}

final Set<int> _seenPlatform = <int>{};
bool _platformPrimed = false;

// Rings for an order a delivery platform sent that the cashier has not seen yet.
void watchPlatformOrders(WidgetRef ref) {
  ref.listen(platformOrdersProvider, (previous, next) {
    final orders = next.value;
    if (orders == null) return;
    final incoming = <int>{
      for (final order in orders)
        if (order.lane == PlatformLane.incoming) order.id,
    };
    if (_platformPrimed && incoming.difference(_seenPlatform).isNotEmpty) {
      AppSound.play(AppCue.online);
    }
    _seenPlatform
      ..clear()
      ..addAll(incoming);
    _platformPrimed = true;
  });
}

// SUMMARY
// Plays a sound when a new online order, a new delivery-platform order or a ready kitchen ticket appears; the first
// load of each list only records what is already there.
