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

final ordersProvider = FutureProvider.autoDispose<List<PosOrder>>((ref) async {
  final filter = ref.watch(ordersFilterProvider);
  final services = ref.read(servicesProvider);
  return OrdersRepository(services.api).list(
    status: filter.status,
    search: filter.search,
    from: filter.from,
    to: filter.to,
  );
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
