import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/db/database.dart';
import 'package:tabletrack_pos/core/db/kv_cache.dart';
import 'package:tabletrack_pos/core/lan/hub_gateway.dart';
import 'package:tabletrack_pos/core/lan/hub_store.dart';

void main() {
  late PosDatabase db;
  late KvCache cache;
  late HubStore store;

  Future<HubReply?> call(String method, String path, [Map<String, dynamic> body = const {}, Map<String, String> query = const {}]) =>
      store.handle(method, path, query, body, 'Bearer staff');

  Map<String, dynamic> data(HubReply? reply) => Map<String, dynamic>.from(reply!.body['data'] as Map);

  Future<Map<String, dynamic>> table(int id) async {
    final reply = await call('GET', '/pos/tables', const {}, const {'include_running': '1'});
    final rows = reply!.body['data'] as List;
    return Map<String, dynamic>.from(rows.firstWhere((row) => row['id'] == id) as Map);
  }

  setUp(() async {
    db = PosDatabase.memory();
    cache = KvCache(db);
    store = HubStore(cache);
    await store.load();
    await cache.write(HubStore.cacheKey('/pos/items', const {}), {
      'success': true,
      'data': [
        {'id': 1, 'item_name': 'Burger', 'price': '100.00', 'is_available': true},
      ],
    });
    await cache.write(HubStore.cacheKey('/pos/tax-settings', const {}), {
      'success': true,
      'data': {
        'tax_mode': 'order',
        'tax_inclusive': false,
        'include_charges_in_tax_base': true,
        'taxes': [
          {'id': 1, 'name': 'VAT', 'percent': 14},
        ],
        'service_charges': [
          {'id': 1, 'name': 'Service', 'type': 'percent', 'value': 10, 'order_types': ['dine_in'], 'is_taxable': true},
        ],
      },
    });
    await cache.write(HubStore.cacheKey('/pos/tables', const {'include_running': '1'}), {
      'success': true,
      'data': [
        {'id': 5, 'table_code': 'T5', 'available_status': 'available'},
        {'id': 6, 'table_code': 'T6', 'available_status': 'available'},
      ],
    });
  });

  tearDown(() => db.close());

  Map<String, dynamic> dineIn(int table, {String action = 'kot', String uuid = 'u1'}) => {
        'uuid': uuid,
        'order_type': 'dine_in',
        'order_type_id': 1,
        'table_id': table,
        'pax': 2,
        'items': [
          {'id': 1, 'quantity': 2},
        ],
        'actions': [action],
      };

  test('a dine-in order follows the backend rules from table to payment', () async {
    final created = await call('POST', '/pos/orders', dineIn(5));
    expect(created!.status, 200);
    final order = data(created);
    final id = order['id'];
    expect(order['money_status'], 'kot');
    expect(order['service_status'], 'confirmed');
    // 200 + 10% service = 220, + 14% tax = 250.80
    expect(order['total'], '250.80');
    expect((await table(5))['is_running'], true);

    final again = await call('POST', '/pos/orders', dineIn(5, uuid: 'u2'));
    expect(again!.status, 422);
    expect(again.body['message'], contains('already has open order'));

    final duplicate = await call('POST', '/pos/orders', dineIn(5));
    expect(duplicate!.body['duplicate'], true);

    final added = await call('PUT', '/pos/orders/$id/items', {
      'items': [
        {'id': 1, 'quantity': 1},
      ],
    });
    expect(data(added)['total'], '376.20');

    expect((await call('POST', '/pos/orders/$id/status', {'service_status': 'served'}))!.status, 200);
    final back = await call('POST', '/pos/orders/$id/status', {'service_status': 'preparing'});
    expect(back!.status, 422);
    final cancelByStatus = await call('POST', '/pos/orders/$id/status', {'service_status': 'cancelled'});
    expect(cancelByStatus!.status, 422);

    final part = data(await call('POST', '/pos/orders/$id/pay', {'amount': '100.00', 'method': 'cash', 'uuid': 'p1'}));
    expect(part['money_status'], 'partially_paid');
    expect(part['table_freed'], false);

    final rest = data(await call('POST', '/pos/orders/$id/pay', {'amount': '300.00', 'method': 'cash', 'uuid': 'p2'}));
    expect(rest['money_status'], 'paid');
    expect(rest['service_status'], 'completed');
    expect(rest['change_due'], '23.80');
    expect(rest['table_freed'], true);
    expect((await table(5))['is_running'], false);

    final payAgain = await call('POST', '/pos/orders/$id/pay', {'amount': '1.00', 'method': 'cash', 'uuid': 'p3'});
    expect(payAgain!.status, 422);

    final next = data(await call('POST', '/pos/orders', dineIn(5, uuid: 'u3')));
    final canceled = data(await call('POST', '/pos/orders/${next['id']}/cancel', {'cancel_reason_text': 'test'}));
    expect(canceled['money_status'], 'canceled');
    expect(canceled['table_freed'], true);

    final open = await call('GET', '/pos/orders', const {}, const {'billing_status': 'open'});
    expect(open!.body['data'] as List, isEmpty);
    // create, items, one accepted status, two payments, second create, cancel; refused writes are not queued
    expect(store.outbox.length, 7);
  });

  test('kitchen screens see tickets sent while offline and their status changes', () async {
    await cache.write(HubStore.cacheKey('/pos/kots', const {'limit': '100'}), {
      'success': true,
      'data': [
        {'id': 30, 'kot_number': '12', 'status': 'in_kitchen', 'items': []},
      ],
    });
    final order = data(await call('POST', '/pos/orders', dineIn(5, action: '')));
    final kot = data(await call('POST', '/pos/orders/${order['id']}/kot', {'order_id': order['id'], 'uuid': 'k1'}));

    Future<List<Map<String, dynamic>>> tickets() async {
      final reply = await call('GET', '/pos/kots', const {}, const {'limit': '100'});
      return [for (final row in reply!.body['data'] as List) Map<String, dynamic>.from(row as Map)];
    }

    final list = await tickets();
    expect(list.map((row) => row['id']), [kot['kot_id'], 30]);
    expect(list.first['table_name'], 'T5');
    expect(list.first['status'], 'pending_confirmation');
    expect((list.first['items'] as List).single['name'], 'Burger');
    expect((list.first['items'] as List).single['quantity'], 2);

    expect((await call('PUT', '/pos/kots/${kot['kot_id']}/status', {'status': 'food_ready'}))!.status, 200);
    expect((await call('PUT', '/pos/kots/30/status', {'status': 'cancelled'}))!.status, 200);
    expect((await call('PUT', '/pos/kots/30/status', {'status': 'done'}))!.status, 400);
    expect((await call('PUT', '/pos/kots/-999/status', {'status': 'served'}))!.status, 404);

    final after = await tickets();
    expect(after.first['status'], 'food_ready');
    expect(after.last['status'], 'cancelled');
    final ready = await call('GET', '/pos/kots', const {}, const {'limit': '100', 'status': 'food_ready'});
    expect((ready!.body['data'] as List).length, 1);
    // create, KOT and the two accepted status changes wait for upload
    expect(store.outbox.length, 4);
  });

  test('a move onto a table with an open order is refused', () async {
    final first = data(await call('POST', '/pos/orders', dineIn(5)));
    await call('POST', '/pos/orders', dineIn(6, uuid: 'u2'));
    final move = await call('PUT', '/pos/orders/${first['id']}', {'table_id': 6});
    expect(move!.status, 422);
    expect(move.body['message'], contains('Merge the orders instead'));
  });

  test('uploads replay in order with the server ids', () async {
    final received = <String>[];
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      received.add('${request.method} ${request.uri.path}');
      await utf8.decoder.bind(request).join();
      final path = request.uri.path;
      final Object reply;
      if (request.method == 'POST' && path.endsWith('/pos/orders')) {
        reply = {'success': true, 'order': {'id': 900}};
      } else if (request.method == 'GET') {
        reply = {
          'success': true,
          'data': {
            'id': 900,
            'items': [
              {'id': 41},
            ],
          },
        };
      } else if (path.endsWith('/kot')) {
        reply = {'success': true, 'data': {'kot_id': 77}};
      } else if (path.endsWith('/items')) {
        reply = {
          'success': true,
          'data': {
            'added_items': [42],
          },
        };
      } else {
        reply = {'success': true, 'data': {}};
      }
      request.response.headers.contentType = ContentType.json;
      request.response.write(jsonEncode(reply));
      await request.response.close();
    });
    final gateway = HubGateway(store, () => 'http://127.0.0.1:${server.port}/api');

    final order = data(await call('POST', '/pos/orders', dineIn(5, action: '')));
    final id = order['id'];
    final added = data(await call('PUT', '/pos/orders/$id/items', {
      'items': [
        {'id': 1, 'quantity': 1},
      ],
    }));
    final kot = data(await call('POST', '/pos/orders/$id/kot', {'order_id': id, 'order_item_ids': added['added_items'], 'uuid': 'k1'}));
    await call('PUT', '/pos/kots/${kot['kot_id']}/status', {'status': 'food_ready'});
    await gateway.flush();
    await server.close(force: true);

    expect(store.failed, isEmpty);
    expect(store.outbox, isEmpty);
    expect(received, [
      'POST /api/pos/orders',
      'GET /api/pos/orders/900',
      'PUT /api/pos/orders/900/items',
      'POST /api/pos/orders/900/kot',
      'PUT /api/pos/kots/77/status',
    ]);
    expect(store.serverIds['$id'], 900);
    expect(store.serverItemIds['${added['added_items'][0]}'], 42);
  });
}
