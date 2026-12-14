import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/api/api_client.dart';
import 'package:tabletrack_pos/core/db/database.dart';
import 'package:tabletrack_pos/core/session/session.dart';
import 'package:tabletrack_pos/core/sync/branch_mirror.dart';
import 'package:tabletrack_pos/features/floor/data/floor_repository.dart';
import 'package:tabletrack_pos/features/floor/domain/models.dart';

class FakeServer extends ApiClient {
  int seq = 10;
  bool reset = false;
  int snapshots = 0;
  final pulls = <int>[];
  List<Map<String, dynamic>> changes = [];

  static const head = {
    'change_log': true,
    'tables': {
      'orders': {
        'key': 'id',
        'owner': null,
        'columns': [
          {'name': 'id', 'type': 'integer'},
          {'name': 'status', 'type': 'text'},
          {'name': 'total', 'type': 'text'},
        ],
      },
      'order_items': {
        'key': 'id',
        'owner': null,
        'columns': [
          {'name': 'id', 'type': 'integer'},
          {'name': 'order_id', 'type': 'integer'},
        ],
      },
      'kots': {
        'key': 'id',
        'owner': null,
        'columns': [
          {'name': 'id', 'type': 'integer'},
          {'name': 'order_id', 'type': 'integer'},
        ],
      },
      'kot_items': {
        'key': 'id',
        'owner': null,
        'columns': [
          {'name': 'id', 'type': 'integer'},
          {'name': 'kot_id', 'type': 'integer'},
        ],
      },
      'menu_items': {
        'key': 'id',
        'owner': null,
        'columns': [
          {'name': 'id', 'type': 'integer'},
          {'name': 'item_name', 'type': 'text'},
        ],
      },
      'menu_item_tax': {
        'key': ['menu_item_id', 'tax_id'],
        'owner': 'menu_item_id',
        'columns': [
          {'name': 'menu_item_id', 'type': 'integer'},
          {'name': 'tax_id', 'type': 'integer'},
        ],
      },
    },
    'foreign_keys': [
      {'table': 'order_items', 'column': 'order_id', 'parent': 'orders', 'on_delete': 'cascade'},
      {'table': 'kots', 'column': 'order_id', 'parent': 'orders', 'on_delete': 'cascade'},
      {'table': 'kot_items', 'column': 'kot_id', 'parent': 'kots', 'on_delete': 'cascade'},
    ],
  };

  static const rows = {
    'orders': [
      {'id': 1, 'status': 'kot', 'total': '12.50'},
      {'id': 2, 'status': 'paid', 'total': '5.00'},
    ],
    'order_items': [
      {'id': 10, 'order_id': 1},
      {'id': 11, 'order_id': 2},
    ],
    'kots': [
      {'id': 20, 'order_id': 1},
    ],
    'kot_items': [
      {'id': 30, 'kot_id': 20},
    ],
    'menu_items': [
      {'id': 5, 'item_name': 'Tea'},
    ],
    'menu_item_tax': [
      {'menu_item_id': 5, 'tax_id': 1},
    ],
  };

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool withUser = true,
    bool withMachine = false,
    bool raw = false,
    bool signOutOn401 = true,
    Map<String, String>? headers,
  }) async {
    if (path == '/pos/sync/snapshot') {
      snapshots++;
      return {...head, 'seq': seq};
    }
    if (path.startsWith('/pos/sync/snapshot/')) {
      final table = path.split('/').last;
      final all = rows[table] ?? const [];
      // One row a page, so paging is exercised.
      final after = query!['after'] as int;
      final page = all.skip(after).take(1).toList();
      return {'rows': page, 'next': after + 1 < all.length ? after + 1 : null};
    }
    pulls.add(query!['since'] as int);
    if (reset) {
      reset = false;
      return {'reset': true, 'changes': [], 'next_seq': query['since'], 'has_more': false};
    }
    final out = changes;
    changes = [];
    return {'reset': false, 'changes': out, 'next_seq': out.isEmpty ? query['since'] : out.last['seq'], 'has_more': false};
  }
}

void main() {
  late PosDatabase db;
  late FakeServer server;
  late BranchMirror mirror;
  final session = Session(deviceId: 'POS-TEST', restaurantId: 1, branchId: 7);

  Future<List<Map<String, Object?>>> all(String table) => mirror.rows('SELECT * FROM "$table" ORDER BY 1');

  setUp(() async {
    db = PosDatabase.memory();
    server = FakeServer();
    mirror = BranchMirror(db, server);
    await mirror.refresh(session);
  });

  tearDown(() async => db.close());

  test('the first refresh copies every table page by page, in the server\'s columns', () async {
    expect(await mirror.ready(session), isTrue);
    expect(await all('orders'), [
      {'id': 1, 'status': 'kot', 'total': '12.50'},
      {'id': 2, 'status': 'paid', 'total': '5.00'},
    ]);
    expect(await all('menu_item_tax'), [
      {'menu_item_id': 5, 'tax_id': 1},
    ]);
  });

  test('a later refresh pulls from where the copy stopped and applies each change', () async {
    server.changes = [
      {'seq': 11, 'table': 'orders', 'id': 2, 'action': 'upsert', 'row': {'id': 2, 'status': 'canceled', 'total': '5.00'}, 'links': {}},
      {'seq': 12, 'table': 'orders', 'id': 3, 'action': 'upsert', 'row': {'id': 3, 'status': 'kot', 'total': '1.00'}, 'links': {}},
    ];
    await mirror.refresh(session);

    expect(server.pulls, [10]);
    expect((await all('orders')).map((row) => row['status']), ['kot', 'canceled', 'kot']);
    await mirror.refresh(session);
    expect(server.pulls, [10, 12]);
  });

  test('deleting an order removes its items, tickets and ticket lines the way MySQL cascades', () async {
    server.changes = [
      {'seq': 11, 'table': 'orders', 'id': 1, 'action': 'delete', 'row': null, 'links': null},
    ];
    await mirror.refresh(session);

    expect((await all('orders')).map((row) => row['id']), [2]);
    expect((await all('order_items')).map((row) => row['id']), [11]);
    expect(await all('kots'), isEmpty);
    expect(await all('kot_items'), isEmpty);
  });

  test('a changed item brings its tax links in full, replacing the old ones', () async {
    server.changes = [
      {
        'seq': 11,
        'table': 'menu_items',
        'id': 5,
        'action': 'upsert',
        'row': {'id': 5, 'item_name': 'Tea'},
        'links': {
          'menu_item_tax': [
            {'menu_item_id': 5, 'tax_id': 2},
            {'menu_item_id': 5, 'tax_id': 3},
          ],
        },
      },
    ];
    await mirror.refresh(session);

    expect((await all('menu_item_tax')).map((row) => row['tax_id']), [2, 3]);
  });

  test('a column the server added later is added on the till too', () async {
    server.changes = [
      {'seq': 11, 'table': 'orders', 'id': 1, 'action': 'upsert', 'row': {'id': 1, 'status': 'kot', 'total': '12.50', 'device_number': 'K1-0042'}, 'links': {}},
    ];
    await mirror.refresh(session);

    expect((await all('orders')).first['device_number'], 'K1-0042');
  });

  test('a gap in the log copies everything again, and so does another branch', () async {
    server.reset = true;
    await mirror.refresh(session);
    expect(server.snapshots, 2);

    final other = Session(deviceId: 'POS-TEST', restaurantId: 1, branchId: 8);
    expect(await mirror.ready(other), isFalse);
    await mirror.refresh(other);
    expect(server.snapshots, 3);
  });

  test('a screen watching a table hears about a pulled change', () async {
    final heard = mirror.watch({'orders'}).first;
    server.changes = [
      {'seq': 11, 'table': 'orders', 'id': 2, 'action': 'upsert', 'row': {'id': 2, 'status': 'billed', 'total': '5.00'}, 'links': {}},
    ];
    await mirror.refresh(session);

    await expectLater(heard.timeout(const Duration(seconds: 2)), completes);
  });

  test('the floor read from the copy marks running, held-on-this-till and locked tables like the server', () async {
    for (final sql in [
      'CREATE TABLE "tables" (id INTEGER PRIMARY KEY, branch_id INTEGER, table_code TEXT, status TEXT, available_status TEXT, area_id INTEGER, seating_capacity INTEGER)',
      'CREATE TABLE "areas" (id INTEGER PRIMARY KEY, area_name TEXT)',
      'CREATE TABLE "table_sessions" (id INTEGER PRIMARY KEY, table_id INTEGER, locked_by_user_id INTEGER, locked_at TEXT)',
      'CREATE TABLE "users" (id INTEGER PRIMARY KEY, name TEXT)',
      'DROP TABLE "orders"',
      'CREATE TABLE "orders" (id INTEGER PRIMARY KEY, table_id INTEGER, status TEXT, date_time TEXT, waiter_id INTEGER)',
      "INSERT INTO areas VALUES (1, 'Hall')",
      "INSERT INTO users VALUES (3, 'Mona'), (4, 'Ali')",
      "INSERT INTO tables VALUES (1, 7, 'T1', 'active', 'available', 1, 4), (2, 7, 'T2', 'active', 'running', 1, 2), (3, 7, 'T3', 'active', 'available', 1, 2), (4, 7, 'T4', 'active', 'available', 1, 2), (5, 8, 'X', 'active', 'available', 1, 2)",
      "INSERT INTO orders VALUES (1, 1, 'kot', '2026-12-12 10:00:00', 3), (2, 2, 'paid', '2026-12-12 09:00:00', 3)",
      "INSERT INTO table_sessions VALUES (1, 4, 4, '2026-12-12 10:00:00')",
    ]) {
      await db.customStatement(sql);
    }
    await db.into(db.offlineOrders).insert(OfflineOrdersCompanion.insert(
          uuid: 'u1',
          payload: '{"table_id": 3}',
          createdAt: DateTime.now(),
          tempNumber: 'K1-0001',
        ));

    final floor = await FloorRepository.fromCopy(mirror, Session(deviceId: 'POS-TEST', restaurantId: 1, branchId: 7, userId: 3));

    expect(floor.map((table) => table.code), ['T1', 'T2', 'T3', 'T4']);
    expect(floor[0].state, TableState.running);
    expect(floor[0].waiterName, 'Mona');
    expect(floor[0].areaName, 'Hall');
    expect(floor[1].state, TableState.available);
    expect(floor[2].state, TableState.running);
    expect(floor[3].state, TableState.lockedByOther);
  });
}
