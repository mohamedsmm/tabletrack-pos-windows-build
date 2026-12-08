import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../kitchen/domain/models.dart';
import '../controllers/providers.dart';
import '../data/orders_repository.dart';
import '../../receipt/controllers/print_controller.dart';
import '../domain/models.dart';
import 'orders_view.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  PosOrder? _selected;
  List<Kot> _kots = const [];
  bool _loadingDetail = false;

  OrdersRepository get _repo => OrdersRepository(ref.read(servicesProvider).api);

  Future<void> _select(PosOrder order) async {
    setState(() {
      _selected = order;
      _kots = const [];
      _loadingDetail = true;
    });
    try {
      final detail = await _repo.get(order.id);
      final kots = await _repo.kots(order.id);
      if (!mounted || _selected?.id != order.id) return;
      setState(() {
        _selected = detail;
        _kots = kots;
        _loadingDetail = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingDetail = false);
    }
  }

  Future<void> _setStatus(PosOrder order, String status) async {
    try {
      await _repo.updateStatus(order.id, status);
    } finally {
      ref.invalidate(ordersProvider);
      if (mounted) await _select(order);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final filter = ref.watch(ordersFilterProvider);
    final controller = ref.read(ordersFilterProvider.notifier);
    return OrdersView(
      orders: orders.value ?? const [],
      loading: orders.isLoading,
      error: orders.hasError ? '${orders.error}' : null,
      filter: filter,
      selected: _selected,
      kots: _kots,
      detailLoading: _loadingDetail,
      onSelect: _select,
      onStatus: controller.setStatus,
      onSearch: controller.setSearch,
      onRefresh: () => ref.invalidate(ordersProvider),
      onAccept: (order) => _setStatus(order, 'confirmed'),
      onReject: (order) => _setStatus(order, 'canceled'),
      onMarkReady: (order) => _setStatus(order, 'ready'),
      onPrint: (order) async {
        final message = await ref.read(printControllerProvider).customerReceipt(order);
        if (message != null) {
          ref.read(noticeProvider.notifier).show(message, isError: true);
        }
      },
    );
  }
}
