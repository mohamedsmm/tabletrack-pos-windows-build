import 'package:flutter/material.dart';
import '../../../core/api/api_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../orders/controllers/providers.dart';
import '../../orders/domain/models.dart';
import '../domain/models.dart';
import 'floor_view.dart';

class FloorScreen extends ConsumerStatefulWidget {
  const FloorScreen({super.key});

  @override
  ConsumerState<FloorScreen> createState() => _FloorScreenState();
}

class _FloorScreenState extends ConsumerState<FloorScreen> {
  int? _selectedId;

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
    final orderNumber = selected?.orderNumber ?? '';
    final order = orderNumber.isEmpty
        ? null
        : ref.watch(tableOrderProvider(orderNumber)).value;

    return FloorView(
      tables: enriched,
      reservations: reservations.value ?? const [],
      loading: tables.isLoading && !tables.hasValue,
      error: tables.hasError ? cashierMessage(tables.error) : null,
      selected: selected,
      order: order,
      onlineOrder: online.value,
      onSelect: (table) => setState(() => _selectedId = table.id),
      onRefresh: () {
        ref.invalidate(tablesProvider);
        ref.invalidate(reservationsProvider);
        ref.invalidate(floorOnlineOrderProvider);
        ref.invalidate(openTableOrdersProvider);
      },
    );
  }
}
