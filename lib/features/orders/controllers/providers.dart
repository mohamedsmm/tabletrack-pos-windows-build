import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/filter.dart';

import '../../../app/providers.dart';
import '../../../core/db/kv_cache.dart';
import '../../delivery/data/delivery_repository.dart';
import '../../delivery/domain/models.dart';
import '../../floor/data/floor_repository.dart';
import '../../floor/domain/models.dart';
import '../../kitchen/data/kitchen_repository.dart';
import '../../kitchen/domain/models.dart';
import '../data/orders_repository.dart';
import '../domain/models.dart';


final ordersFilterProvider =
    NotifierProvider<OrdersFilterController, OrdersFilter>(OrdersFilterController.new);

class OrdersFilterController extends Notifier<OrdersFilter> {
  @override
  OrdersFilter build() => const OrdersFilter();

  void setStatus(String? status) => state = OrdersFilter(
      status: status, search: state.search, from: state.from, to: state.to, shiftId: state.shiftId);

  void setSearch(String search) => state = OrdersFilter(
      status: state.status, search: search, from: state.from, to: state.to, shiftId: state.shiftId);

  void setRange(DateTime? from, DateTime? to) => state = OrdersFilter(
      status: state.status, search: state.search, from: from, to: to, shiftId: state.shiftId);

  void setShift(int? shiftId) => state = OrdersFilter(
      status: state.status, search: state.search, from: state.from, to: state.to, shiftId: shiftId);
}

final operationalShiftsProvider = FutureProvider<List<OperationalShift>>((ref) async {
  final services = ref.read(servicesProvider);
  return OrdersRepository(services.api, KvCache(services.db)).operationalShifts();
});

final orderCountersProvider =
    FutureProvider<OrderCounters>((ref) async {
  final filter = ref.watch(ordersFilterProvider);
  final services = ref.read(servicesProvider);
  return OrdersRepository(services.api, KvCache(services.db)).counters(
    from: filter.from,
    to: filter.to,
    operationalShiftId: filter.shiftId,
  );
});

final ordersProvider = FutureProvider<OrderPage>((ref) async {
  final filter = ref.watch(ordersFilterProvider);
  final services = ref.read(servicesProvider);
  return OrdersRepository(services.api, KvCache(services.db)).list(
    status: filter.status,
    search: filter.search,
    from: filter.from,
    to: filter.to,
    operationalShiftId: filter.shiftId,
  );
});

/// Open (unpaid) orders, used to fill the running amount and waiter on the
/// floor. The list route caps at 200 rows, so billing_status=open keeps this
/// small on a busy branch.
final openTableOrdersProvider =
    FutureProvider<List<PosOrder>>((ref) async {
  final services = ref.read(servicesProvider);
  final page = await OrdersRepository(services.api, KvCache(services.db))
      .list(billingStatus: 'open', limit: 200);
  return page.orders;
});

final tablesProvider = FutureProvider<List<PosTable>>((ref) async {
  final services = ref.read(servicesProvider);
  final session = ref.read(sessionProvider);
  if (await services.mirror.ready(session)) return FloorRepository.fromCopy(services.mirror, session);
  final tables = await FloorRepository(services.api, KvCache(services.db)).tables();
  final List<PosOrder> open;
  try {
    open = await ref.watch(openTableOrdersProvider.future);
  } catch (_) {
    return tables;
  }
  // TableTrack can leave a table marked running after its order closed; with no open order on it, it is free.
  final busy = {for (final order in open) ?order.tableId};
  return [
    for (final table in tables)
      table.isRunning && !busy.contains(table.id)
          ? PosTable(
              id: table.id,
              code: table.code,
              areaName: table.areaName,
              areaId: table.areaId,
              seats: table.seats,
            )
          : table,
  ];
});

final reservationsProvider = FutureProvider<List<Reservation>>((ref) async {
  final services = ref.read(servicesProvider);
  return FloorRepository(services.api).todayReservations();
});

final kitchenProvider = FutureProvider<List<Kot>>((ref) async {
  final services = ref.read(servicesProvider);
  return KitchenRepository(services.api, KvCache(services.db)).tickets();
});

final deliveryExecutivesProvider =
    FutureProvider<List<DeliveryExecutive>>((ref) async {
  final services = ref.read(servicesProvider);
  return DeliveryRepository(services.api, KvCache(services.db)).executives();
});

final deliveryOrdersProvider = FutureProvider<List<PosOrder>>((ref) async {
  final services = ref.read(servicesProvider);
  return DeliveryRepository(services.api, KvCache(services.db)).activeOrders();
});

final orderDetailProvider =
    FutureProvider.autoDispose.family<PosOrder, int>((ref, id) async {
  final services = ref.read(servicesProvider);
  return OrdersRepository(services.api).get(id);
});

/// The running order of one table, fetched by its order number so the floor
/// detail panel can show real item lines instead of a bare total.
// By id: order numbers restart every day, so a number search could return yesterday's order.
final tableOrderProvider =
    FutureProvider.autoDispose.family<PosOrder, int>((ref, id) async {
  final services = ref.read(servicesProvider);
  return OrdersRepository(services.api).get(id);
});

/// An online order that is waiting for the cashier to accept it, used by the
/// floor banner.
final floorOnlineOrderProvider =
    FutureProvider<PosOrder?>((ref) async {
  final services = ref.read(servicesProvider);
  final rows =
      (await OrdersRepository(services.api).list(status: 'placed', limit: 10))
          .orders;
  for (final order in rows) {
    if (order.isOnline) return order;
  }
  return null;
});
