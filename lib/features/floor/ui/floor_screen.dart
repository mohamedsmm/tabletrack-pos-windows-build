import 'package:flutter/material.dart';
import '../../../core/api/api_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/money.dart';
import '../../orders/controllers/providers.dart';
import '../../orders/data/orders_repository.dart';
import '../../orders/domain/models.dart';
import '../../receipt/controllers/print_controller.dart';
import '../../sale/controllers/sale_controller.dart';
import '../../sale/ui/main_view.dart' show TablePicker;
import '../../sale/ui/payment_flow.dart';
import '../domain/models.dart';
import 'floor_view.dart';
import 'table_dialogs.dart';

class FloorScreen extends ConsumerStatefulWidget {
  const FloorScreen({super.key, required this.onOpenSale});

  final VoidCallback onOpenSale;

  @override
  ConsumerState<FloorScreen> createState() => _FloorScreenState();
}

class _FloorScreenState extends ConsumerState<FloorScreen> {
  int? _selectedId;
  PosOrder? _order;
  List<PosTable> _tables = const [];

  @override
  Widget build(BuildContext context) {
    final tables = ref.watch(tablesProvider);
    final reservations = ref.watch(reservationsProvider);
    final online = ref.watch(floorOnlineOrderProvider);
    final rows = tables.value ?? const <PosTable>[];
    PosTable? selected;
    if (rows.isNotEmpty) {
      selected = rows.firstWhere(
        (table) => table.isRunning,
        orElse: () => rows.first,
      );
      for (final table in rows) {
        if (table.id == _selectedId) {
          selected = table;
          break;
        }
      }
    }
    final openOrders =
        ref.watch(openTableOrdersProvider).value ?? const <PosOrder>[];
    // A table can carry more than one open order; the newest one is the bill the
    // cashier is working on, so it wins.
    final byTableId = <int, PosOrder>{};
    for (final order in openOrders) {
      final id = order.tableId;
      if (id == null) continue;
      final current = byTableId[id];
      if (current == null || order.id > current.id) byTableId[id] = order;
    }
    final enriched = [
      for (final table in rows)
        if (byTableId[table.id] != null)
          PosTable(
            id: table.id,
            code: table.code,
            areaName: table.areaName,
            areaId: table.areaId,
            seats: table.seats,
            state: table.state,
            lockedByName: table.lockedByName,
            lockedByUserId: table.lockedByUserId,
            orderNumber: byTableId[table.id]!.orderNumber,
            runningTotal: byTableId[table.id]!.total,
            pax: table.pax > 0 ? table.pax : byTableId[table.id]!.pax,
            runningMinutes: table.runningMinutes,
            waiterName: table.waiterName ?? byTableId[table.id]!.cashierName,
            hasKot: table.hasKot,
          )
        else
          table,
    ];
    final openId = selected == null ? null : byTableId[selected.id]?.id;
    final order = openId == null ? null : ref.watch(tableOrderProvider(openId)).value;
    _order = order;
    _tables = enriched;

    final session = ref.watch(sessionProvider);
    final canUpdate = session.can('Update Order');
    final canPay = session.can('Bill and Payment');
    return FloorView(
      tables: enriched,
      reservations: reservations.value ?? const [],
      loading: tables.isLoading && !tables.hasValue,
      error: tables.hasError ? cashierMessage(tables.error) : null,
      selected: selected,
      order: order,
      onlineOrder: online.value,
      onSelect: (table) => setState(() => _selectedId = table.id),
      onAddItems: session.can('Create Order') ? _addItems : null,
      onPay: canPay ? (table) => _withOrder(table, _pay) : null,
      onBill: canPay ? (table) => _withOrder(table, _bill) : null,
      onSplit: canPay ? (table) => _withOrder(table, _split) : null,
      onMove: canUpdate ? (table) => _withOrder(table, _move) : null,
      onMerge: canUpdate ? _merge : null,
      onAcknowledge: canUpdate ? _acknowledge : null,
      onRefresh: _reload,
    );
  }

  OrdersRepository get _orders =>
      OrdersRepository(ref.read(servicesProvider).api);

  void _notice(String message, {bool error = false}) => ref
      .read(noticeProvider.notifier)
      .show(message, isError: error, isSuccess: !error);

  void _reload() {
    ref.invalidate(tablesProvider);
    ref.invalidate(reservationsProvider);
    ref.invalidate(floorOnlineOrderProvider);
    ref.invalidate(openTableOrdersProvider);
    ref.invalidate(tableOrderProvider);
  }

  // Every table action works on the order the panel shows, as the server sent it.
  void _withOrder(PosTable table, Future<void> Function(PosOrder order) action) {
    final order = _order;
    if (!table.isRunning || order == null) {
      _notice('لا يوجد طلب مفتوح على هذه الطاولة.', error: true);
      return;
    }
    _guard(() => action(order));
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      if (mounted) _notice(cashierMessage(error), error: true);
    }
    if (mounted) _reload();
  }

  void _addItems(PosTable table) {
    final order = _order;
    if (table.isRunning && order == null) {
      _notice('جارٍ تحميل طلب الطاولة، حاول بعد لحظة.', error: true);
      return;
    }
    ref
        .read(saleProvider.notifier)
        .startOnTable(table, openOrder: table.isRunning ? order : null);
    widget.onOpenSale();
  }

  Future<void> _pay(PosOrder order) async {
    await collectPayment(context, ref, order);
  }

  Future<void> _bill(PosOrder order) async {
    final fresh = await _orders.closeBill(order);
    final failure = await ref.read(printControllerProvider).customerReceipt(fresh);
    if (mounted) _notice(failure ?? 'تمت طباعة الحساب.', error: failure != null);
  }

  // Each share goes through the normal payment route, so the drawer and the money status move as usual.
  Future<void> _split(PosOrder order) async {
    final parts = await showDialog<int>(
      context: context,
      builder: (_) => const SplitDialog(),
    );
    if (parts == null) return;
    for (var left = parts; left > 0; left--) {
      final fresh = await _orders.get(order.id);
      final due = fresh.total.minor - fresh.amountPaid.minor;
      if (due <= 0 || !mounted) return;
      final share = Money(left == 1 ? due : due ~/ left);
      if (!await collectPayment(context, ref, fresh, share: share)) return;
    }
  }

  Future<void> _move(PosOrder order) async {
    final picked = await showDialog<PosTable>(
      context: context,
      builder: (_) => TablePicker(tables: _tables),
    );
    if (picked == null) return;
    await _orders.moveTable(order.id, picked.id);
    if (!mounted) return;
    setState(() => _selectedId = picked.id);
    _notice('تم نقل الطلب #${order.orderNumber} إلى طاولة ${picked.label}.');
  }

  void _merge(PosTable table) {
    final orders = [
      for (final order in ref.read(openTableOrdersProvider).value ?? const <PosOrder>[])
        if (order.tableId == table.id) order,
    ]..sort((a, b) => a.id.compareTo(b.id));
    if (orders.length < 2) {
      _notice('يوجد طلب مفتوح واحد فقط على هذه الطاولة.', error: true);
      return;
    }
    // The oldest order is the one the server points new items to, so it keeps its number.
    final target = orders.first;
    _guard(() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => MergeDialog(
          numbers: [for (final order in orders.skip(1)) order.orderNumber],
          target: target.orderNumber,
        ),
      );
      if (confirmed != true) return;
      await _orders.merge([for (final order in orders) order.id], targetId: target.id);
      if (mounted) _notice('تم دمج الطلبات في الطلب #${target.orderNumber}.');
    });
  }

  void _acknowledge(PosOrder online) => _guard(() async {
        await _orders.updateServiceStatus(online.id, 'confirmed');
        if (mounted) _notice('تم تأكيد الطلب #${online.orderNumber}.');
      });
}
