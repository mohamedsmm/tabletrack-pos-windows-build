import 'dart:async';

import 'package:flutter/material.dart';
import '../../../core/api/api_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/kv_cache.dart';
import '../../../app/providers.dart';
import '../../kitchen/domain/models.dart';
import '../controllers/providers.dart';
import '../data/orders_repository.dart';
import '../../receipt/controllers/print_controller.dart';
import '../domain/models.dart';
import '../../refund/ui/refund_screen.dart';
import '../../sale/controllers/sale_controller.dart';
import 'cancel_order_dialog.dart';
import 'orders_view.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key, required this.onOpenSale});

  final VoidCallback onOpenSale;

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  PosOrder? _selected;
  List<Kot> _kots = const [];
  bool _loadingDetail = false;
  StreamSubscription<String>? _cacheChanges;

  @override
  void initState() {
    super.initState();
    // The panel opened on the saved order; the server's newer copy replaces it.
    _cacheChanges = KvCache.changes.stream.listen((key) {
      final selected = _selected;
      if (selected != null && key.startsWith('/pos/orders/${selected.id}')) _select(selected);
    });
  }

  @override
  void dispose() {
    _cacheChanges?.cancel();
    super.dispose();
  }

  OrdersRepository get _repo {
    final services = ref.read(servicesProvider);
    return OrdersRepository(services.api, KvCache(services.db), services.sync);
  }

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

  /// Cancel goes through its own route, never a status write: a status write
  /// carrying `cancel` deletes the order on the server.
  Future<void> _cancel(PosOrder order) async {
    final reason = await askCancelReason(context, order);
    if (reason == null || !mounted) return;
    try {
      final queued = await _repo.cancel(order.id, reason: reason);
      ref.invalidate(ordersProvider);
      if (!queued) await _select(order);
      if (mounted) {
        ref.read(noticeProvider.notifier).show(queued ? 'لا يوجد اتصال: حُفظ التغيير على الجهاز ويُرسل تلقائيًا عند عودة الاتصال.' : 'تم إلغاء الطلب.');
      }
    } catch (error) {
      if (mounted) {
        ref.read(noticeProvider.notifier).show(
          cashierMessage(error),
          isError: true,
        );
      }
    }
  }

  Future<void> _refund(PosOrder order) async {
    final done = await showRefundDialog(context, order);
    if (!done || !mounted) return;
    ref.invalidate(ordersProvider);
    await _select(order);
    if (mounted) ref.read(noticeProvider.notifier).show('تم تسجيل المرتجع.', isSuccess: true);
  }

  Future<void> _setStatus(PosOrder order, String status) async {
    try {
      final queued = await _repo.updateServiceStatus(order.id, status);
      if (mounted) {
        ref.read(noticeProvider.notifier).show(queued ? 'لا يوجد اتصال: حُفظ التغيير على الجهاز ويُرسل تلقائيًا عند عودة الاتصال.' : 'تم تحديث حالة الطلب.');
      }
    } catch (error) {
      // A 422 here is the server refusing a move it does not allow (for
      // example paid -> kot, or anything leaving completed). Say so instead of
      // leaving the cashier with a button that looks dead.
      if (mounted) {
        ref.read(noticeProvider.notifier).show(
          cashierMessage(error),
          isError: true,
        );
      }
    } finally {
      ref.invalidate(ordersProvider);
      // Completing an order frees its table on the server.
      ref.invalidate(openTableOrdersProvider);
      if (mounted) await _select(order);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final filter = ref.watch(ordersFilterProvider);
    final controller = ref.read(ordersFilterProvider.notifier);
    final session = ref.watch(sessionProvider);
    final canUpdate = session.can('Update Order');
    return OrdersView(
      orders: orders.value?.orders ?? const [],
      total: orders.value?.total ?? 0,
      counters: ref.watch(orderCountersProvider).value ?? OrderCounters.empty,
      loading: orders.isLoading && !orders.hasValue,
      error: orders.hasError ? cashierMessage(orders.error) : null,
      filter: filter,
      selected: _selected,
      kots: _kots,
      detailLoading: _loadingDetail,
      onSelect: _select,
      onStatus: controller.setStatus,
      onSearch: controller.setSearch,
      onShift: controller.setShift,
      onRefresh: () => ref.invalidate(ordersProvider),
      onAccept: canUpdate ? (order) => _setStatus(order, 'confirmed') : null,
      onReject: canUpdate ? _cancel : null,
      onMarkReady: canUpdate ? (order) => _setStatus(order, order.nextService!) : null,
      onCancel: canUpdate ? _cancel : null,
      onAddItems: canUpdate && session.can('Create Order')
          ? (order) {
              ref.read(saleProvider.notifier).startOnOrder(order);
              widget.onOpenSale();
            }
          : null,
      onRefund: session.can('Refund Payments') ? _refund : null,
      onPrint: (order) async {
        final notice = ref.read(noticeProvider.notifier);
        notice.show('جارٍ طباعة الطلب ${order.displayNumber}…');
        final failure = await ref.read(printControllerProvider).customerReceipt(order);
        notice.show(failure ?? 'طُبع الطلب ${order.displayNumber}.', isError: failure != null, isSuccess: failure == null);
      },
    );
  }
}
