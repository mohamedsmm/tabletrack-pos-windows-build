import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/filter.dart';

import '../../../app/providers.dart';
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

  void setStatus(String? status) =>
      state = OrdersFilter(status: status, search: state.search, from: state.from, to: state.to);

  void setSearch(String search) =>
      state = OrdersFilter(status: state.status, search: search, from: state.from, to: state.to);

  void setRange(DateTime? from, DateTime? to) =>
      state = OrdersFilter(status: state.status, search: state.search, from: from, to: to);
}

final orderCountersProvider =
    FutureProvider.autoDispose<OrderCounters>((ref) async {
  final filter = ref.watch(ordersFilterProvider);
  final services = ref.read(servicesProvider);
  return OrdersRepository(services.api).counters(
    from: filter.from,
    to: filter.to,
  );
});

final ordersProvider = FutureProvider.autoDispose<OrderPage>((ref) async {
  final filter = ref.watch(ordersFilterProvider);
  final services = ref.read(servicesProvider);
  return OrdersRepository(services.api).list(
    status: filter.status,
    search: filter.search,
    from: filter.from,
    to: filter.to,
  );
});

/// Open (unpaid) orders, used to fill the running amount and waiter on the
/// floor. The list route caps at 200 rows, so billing_status=open keeps this
/// small on a busy branch.
final openTableOrdersProvider =
    FutureProvider.autoDispose<List<PosOrder>>((ref) async {
  final services = ref.read(servicesProvider);
  final page = await OrdersRepository(services.api)
      .list(billingStatus: 'open', limit: 200);
  return page.orders;
});

final tablesProvider = FutureProvider.autoDispose<List<PosTable>>((ref) async {
  final services = ref.read(servicesProvider);
  return FloorRepository(services.api).tables();
});

final reservationsProvider = FutureProvider.autoDispose<List<Reservation>>((ref) async {
  final services = ref.read(servicesProvider);
  return FloorRepository(services.api).todayReservations();
});

final kitchenProvider = FutureProvider.autoDispose<List<Kot>>((ref) async {
  final services = ref.read(servicesProvider);
  return KitchenRepository(services.api).tickets();
});

final deliveryExecutivesProvider =
    FutureProvider.autoDispose<List<DeliveryExecutive>>((ref) async {
  final services = ref.read(servicesProvider);
  return DeliveryRepository(services.api).executives();
});

final deliveryOrdersProvider = FutureProvider.autoDispose<List<PosOrder>>((ref) async {
  final services = ref.read(servicesProvider);
  return DeliveryRepository(services.api).activeOrders();
});

final orderDetailProvider =
    FutureProvider.autoDispose.family<PosOrder, int>((ref, id) async {
  final services = ref.read(servicesProvider);
  return OrdersRepository(services.api).get(id);
});

/// The running order of one table, fetched by its order number so the floor
/// detail panel can show real item lines instead of a bare total.
final tableOrderProvider =
    FutureProvider.autoDispose.family<PosOrder?, String>((ref, number) async {
  if (number.trim().isEmpty) return null;
  final services = ref.read(servicesProvider);
  final repo = OrdersRepository(services.api);
  final rows = (await repo.list(search: number, limit: 5)).orders;
  PosOrder? match;
  for (final order in rows) {
    if (order.orderNumber == number) {
      match = order;
      break;
    }
  }
  if (match == null) return null;
  return repo.get(match.id);
});

/// An online order that is waiting for the cashier to accept it, used by the
/// floor banner.
final floorOnlineOrderProvider =
    FutureProvider.autoDispose<PosOrder?>((ref) async {
  final services = ref.read(servicesProvider);
  final rows =
      (await OrdersRepository(services.api).list(status: 'placed', limit: 10))
          .orders;
  for (final order in rows) {
    if (order.isOnline) return order;
  }
  return null;
});
