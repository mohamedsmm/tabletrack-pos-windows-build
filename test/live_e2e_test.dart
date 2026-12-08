import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/api/api_client.dart';
import 'package:tabletrack_pos/core/json.dart';
import 'package:tabletrack_pos/core/money.dart';
import 'package:tabletrack_pos/features/auth/data/auth_repository.dart';
import 'package:tabletrack_pos/features/catalog/domain/models.dart';
import 'package:tabletrack_pos/features/orders/data/orders_repository.dart';
import 'package:tabletrack_pos/features/orders/domain/models.dart';
import 'package:tabletrack_pos/features/sale/domain/cart.dart';
import 'package:tabletrack_pos/features/shift/data/shift_repository.dart';
import 'dart:math';

const machineToken =
    'Fjw0spsw7CnY6MN9cKxFBYxpUxzsdn7hXKz2fxZQGdC1Oo54m0W6FuUtuxcnB01c';

void main() {
  setUpAll(() {
    // flutter_test blocks real sockets; this run is meant to hit the server.
    HttpOverrides.global = null;
  });

  test('live order lifecycle', () async {
    final api = ApiClient(baseUrl: 'https://pos.icodet.net/api/application-integration')
      ..machineToken = machineToken;
    final user = await AuthRepository(api).pinLogin(userId: 10, pin: '1234');
    api.userToken = user.token;
    print('STEP1 login ok user=${user.id} name=${user.name} branch=${user.branchId}');

    final rawItems = await api.get('/pos/items', withMachine: true);
    final items = asMapList(rawItems).map(MenuItem.fromJson).toList();
    print('STEP2 items=${items.length}');
    MenuItem? pick;
    Variation? variation;
    for (final item in items) {
      if (item.variations.isNotEmpty) {
        pick = item;
        variation = item.variations.first;
        break;
      }
    }
    pick ??= items.isEmpty ? null : items.first;
    print('STEP2b pick=${pick?.id} ${pick?.name} price=${pick?.priceFor(null).minor} variation=${variation?.id} ${variation?.name}');

    final rawTables = await api.get('/pos/tables', withMachine: true);
    final tables = asMapList(rawTables);
    final table = tables.isEmpty ? null : tables.first;
    print('STEP3 tables=${tables.length} pick=${table?['id']} ${table?['table_name'] ?? table?['name']} keys=${table?.keys.take(8).toList()}');

    final shift = ShiftRepository(api);
    var session = await shift.activeSession();
    print('STEP4 active session=${session?.id} status=${session?.status}');
    if (session == null) {
      session = await shift.open(openingBalance: Money(20000));
      print('STEP4b opened id=${session.id} opening=${session.openingBalance.minor}');
    }

    final orderUuid = uuid4();
    final line = CartLine(
      lineId: 'l1',
      itemId: pick!.id,
      name: pick.name,
      unitPrice: variation?.price ?? pick.priceFor(null),
      quantity: 1,
      variationId: variation?.id,
      variationName: variation?.name,
    );
    final created = await api.post(
      '/pos/orders',
      body: {
        'uuid': orderUuid,
        'items': [line.toOrderItem()],
        'order_type': 'dine_in',
        if (table != null) 'table_id': asInt(table['id']),
        'pax': 2,
        'actions': <String>[],
        'placed_via': 'pos',
      },
      withMachine: true,
    );
    final createdMap = asMap(created);
    final orderId = asInt(pick2(createdMap)) ?? 0;
    print('STEP5 created id=$orderId keys=${createdMap.keys.take(8).toList()}');

    final kotUuid = uuid4();
    final kot = await OrdersRepository(api).createKot(orderId, uuid: kotUuid);
    print('STEP6 kot ok uuid=$kotUuid reply=${kot.runtimeType}');

    final payUuid = uuid4();
    final paid = await api.post(
      '/pos/orders/$orderId/pay',
      body: {
        'order_id': orderId,
        'amount': Money(20000).toApi(),
        'method': 'cash',
        'uuid': payUuid,
      },
      withMachine: true,
    );
    final paidMap = asMap(paid);
    print('STEP7 pay keys=${paidMap.keys.take(10).toList()}');

    final detail = await OrdersRepository(api).get(orderId);
    print('STEP8 detail id=${detail.id} status=${detail.status} money=${detail.moneyStatus} total=${detail.total.minor} paid=${detail.amountPaid.minor}');

    final closed = await shift.close(
      sessionId: session.id,
      countedCash: Money(20000 + detail.total.minor),
      expectedCash: Money(20000 + detail.total.minor),
    );
    print('STEP9 closed id=${closed.id} status=${closed.status}');
  });
}

/// The create reply nests the order under `order`, but the id also sits at the
/// top level on some routes.
int? pick2(Map<String, dynamic> json) =>
    asInt(json['id']) ?? asInt(asMap(json['order'])['id']);

/// A v4 uuid without pulling the app's dependency into the harness.
String uuid4() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  String hex(int from, int to) => bytes
      .sublist(from, to)
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
}
