import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/orders/controllers/providers.dart';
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
