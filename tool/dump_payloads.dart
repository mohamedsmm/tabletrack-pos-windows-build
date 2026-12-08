// Prints the exact bodies the app sends for one full dine-in order, straight
// from the serializers the app uses (`buildOrderPayload`, `paymentPayload`,
// `kotPayload`, `openSessionPayload`, `closeSessionPayload`). Nothing here is
// written by hand: this file only fills a SaleState and calls them.
//
//   dart run tool/dump_payloads.dart
import 'dart:convert';
import 'dart:io';

import 'package:tabletrack_pos/core/money.dart';
import 'package:tabletrack_pos/features/floor/domain/models.dart';
import 'package:tabletrack_pos/features/order/data/payloads.dart';
import 'package:tabletrack_pos/features/orders/domain/models.dart';
import 'package:tabletrack_pos/features/sale/domain/cart.dart';
import 'package:tabletrack_pos/features/sale/domain/order_payload.dart';
import 'package:tabletrack_pos/features/sale/domain/sale_state.dart';
import 'package:tabletrack_pos/features/shift/data/session_payloads.dart';

const orderUuid = 'b1c9e0a4-5d2f-4c8b-9a11-7e3d2f6c4a90';
const paymentUuid = 'c4a1f7e2-9b3d-4e60-8f2a-1d5c7b9e3a42';
const kotUuid = 'd7e2b3c5-1a4f-4b89-9c03-6f8a2d4e1b77';
const openUuid = 'e2f5a8c1-7b3d-4d21-8a64-3c9e5b7f2d18';
const closeUuid = 'f9a3c6d2-4e8b-4a17-9d35-2b6c8e1f4a55';

/// The first table the branch reports as free, straight from the live
/// `GET /pos/tables` response saved at /tmp/tables.json. A taken table would be
/// refused by the server, so the dump must not invent one.
PosTable freeTable() {
  final raw = jsonDecode(File('/tmp/tables.json').readAsStringSync()) as Map;
  final rows = (raw['tables'] ?? raw['data'] ?? const []) as List;
  for (final row in rows.whereType<Map>()) {
    if ((row['available_status'] ?? '') == 'available' &&
        row['is_running'] != true &&
        row['is_locked_by_other_user'] != true) {
      return PosTable.fromJson(Map<String, dynamic>.from(row));
    }
  }
  throw StateError('no free table in /tmp/tables.json');
}

/// Service and tax percentages from the live `GET /pos/tax-settings`.
({int service, int tax}) taxSettings() {
  final raw = jsonDecode(File('/tmp/tax_settings.json').readAsStringSync()) as Map;
  final data = raw['data'] is Map ? raw['data'] as Map : raw;
  return (
    service: (data['service_charge_percent'] as num?)?.toInt() ?? 0,
    tax: (data['tax_percent'] as num?)?.toInt() ?? 0,
  );
}

/// The branch's active cash register, from the live `GET /pos/cash-registers`.
int cashRegisterId() {
  final rows = jsonDecode(File('/tmp/cash_registers.json').readAsStringSync()) as List;
  for (final row in rows.whereType<Map>()) {
    if (row['is_active'] == true) return (row['id'] as num).toInt();
  }
  throw StateError('no active cash register');
}

void main() {
  final dineIn = const OrderType(id: 1, slug: 'dine_in', name: 'صالة');
  final table = freeTable();
  final settings = taxSettings();
  final state = SaleState(
    orderTypes: [dineIn],
    orderType: dineIn,
    table: table,
    pax: 2,
    // Straight from GET /pos/tax-settings for this branch.
    servicePercent: settings.service,
    taxPercent: settings.tax,
    cart: [
      // Item 1 with its «وجبة» variation (+40), both ids from GET /pos/items.
      CartLine(
        lineId: 'line-1',
        itemId: 1,
        name: 'كفتة مشوية',
        unitPrice: Money.fromJson(220),
        variationId: 18,
        variationName: 'وجبة',
      ),
    ],
  );

  final orderPayload = buildOrderPayload(
    state,
    uuid: orderUuid,
    action: 'kot',
  );
  final totals = state.totals;
  final payment = paymentPayload(
    orderId: 96,
    amount: totals.total,
    method: 'cash',
    uuid: paymentUuid,
    at: DateTime.parse('2026-12-08T10:12:00+02:00'),
  );
  final syncBody = {
    'orders': [
      {
        'uuid': orderUuid,
        'created_at': '2026-12-08T10:11:30.000+02:00',
        'payload': orderPayload,
        if (payment.isNotEmpty) 'payment': payment,
        'offline_approved_by': null,
      },
    ],
  };
  final kot = kotPayload(
    orderId: 96,
    uuid: kotUuid,
    itemIds: [1234],
    kitchenPlaceId: 1,
  );
  final sessionOpen = openSessionPayload(
    openingBalance: Money.fromJson(500),
    uuid: openUuid,
    // The register id comes from the branch's cash registers. Set it from the
    // environment so the dump never invents one: CASH_REGISTER_ID=.. dart run
    cashRegisterId: cashRegisterId(),
    counts: const {1: 2, 2: 3},
  );
  final sessionClose = closeSessionPayload(
    countedCash: Money.fromJson(691.52),
    uuid: closeUuid,
    counts: {1: 2, 2: 3, 3: 1},
    note: 'إقفال وردية الصباح',
    expectedCash: totals.total + Money.fromJson(500),
  );

  final files = {
    '01_sync_orders.json': syncBody,
    '02_pay.json': payment,
    '03_kot.json': kot,
    '04_session_open.json': sessionOpen,
    '05_session_close.json': sessionClose,
  };
  final dir = Directory('/downloads/payloads')..createSync(recursive: true);
  files.forEach((name, body) {
    final text = const JsonEncoder.withIndent('  ').convert(body);
    File('${dir.path}/$name').writeAsStringSync(text);
    print('--- $name');
    print(text);
  });
}
