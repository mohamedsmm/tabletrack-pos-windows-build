import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/api/api_client.dart';
import 'package:tabletrack_pos/core/api/api_exception.dart';
import 'package:tabletrack_pos/core/db/database.dart';
import 'package:tabletrack_pos/core/session/session.dart';
import 'package:tabletrack_pos/core/sync/sync_service.dart';

class FakeServer extends ApiClient {
  bool offline = false;
  Duration delay = Duration.zero;
  final orders = <String, Map<String, dynamic>>{};
  final payments = <String>{};
  int creates = 0;

  ApiException get _down => ApiException(failure: ApiFailure.offline, message: 'offline');

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool withUser = true,
    bool withMachine = false,
    bool raw = false,
    bool signOutOn401 = true,
    Map<String, String>? headers,
  }) async => {'device_code': 'K1', 'last_number': 41, 'offline_first': true};

  @override
  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool withUser = true,
    bool withMachine = false,
    String? asUser,
  }) async {
    await Future<void>.delayed(delay);
    if (offline) throw _down;
    final data = Map<String, dynamic>.from(body as Map);
    if (path == '/pos/orders') {
      creates++;
      final order = orders.putIfAbsent(data['uuid'] as String, () => {
            'id': orders.length + 100,
            'order_number': 'ORD-${orders.length + 1}',
            'device_number': data['device_number'],
          });
      return {'order': order};
    }
    if (path.endsWith('/pay')) payments.add(data['uuid'] as String);
    return {'success': true};
  }
}

void main() {
  late PosDatabase db;
  late FakeServer server;
  late SyncService sync;

  Future<String> sell(String uuid) async => sync.saveLocalOrder(
        uuid: uuid,
        payload: {'uuid': uuid, 'order_type': 'pickup', 'items': [{'id': 1, 'quantity': 1}]},
        profile: await sync.deviceProfile(),
        userId: null,
        userName: null,
      );

  setUp(() async {
    db = PosDatabase.memory();
    server = FakeServer();
    sync = SyncService(db, server, () => Session(deviceId: 'POS-TEST', machineToken: 'machine'));
    await sync.refreshDeviceProfile();
  });

  tearDown(() async => db.close());

  test('numbers carry on after the last one the server saw, and a resend keeps its number', () async {
    expect(await sell('a0000000-0000-4000-8000-000000000001'), 'K1-0042');
    expect(await sell('a0000000-0000-4000-8000-000000000001'), 'K1-0042');
    expect(await sell('a0000000-0000-4000-8000-000000000002'), 'K1-0043');
    expect(await sync.pendingOrders(), 2);
  });

  test('with the internet cut the order is saved at once and goes up once when it is back', () async {
    server.offline = true;
    await sell('a0000000-0000-4000-8000-000000000003');
    final outcome = await sync.flush();
    expect(outcome.online, isFalse);
    expect(await sync.pendingOrders(), 1);

    server.offline = false;
    await sync.flush();
    await sync.flush();
    expect(server.creates, 1);
    expect(server.orders.values.single['device_number'], 'K1-0042');
    expect(await sync.pendingOrders(), 0);
  });

  test('on a slow line the sale does not wait, and overlapping uploads send the order once', () async {
    server.delay = const Duration(seconds: 2);
    final watch = Stopwatch()..start();
    await sell('a0000000-0000-4000-8000-000000000004');
    expect(watch.elapsedMilliseconds, lessThan(500));

    await Future.wait([sync.flush(), sync.flush(), sync.flush()]);
    expect(server.creates, 1);
  });

  test('a payment taken while its order is uploading is sent after it, once', () async {
    server.delay = const Duration(milliseconds: 300);
    const uuid = 'a0000000-0000-4000-8000-000000000005';
    await sell(uuid);
    final upload = sync.flush();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await sync.attachOfflinePayment(uuid: uuid, payment: {'amount': '10.00', 'method': 'cash', 'uuid': 'pay-1'});
    await upload;
    await sync.flush();
    expect(server.payments, {'pay-1'});
    final queued = await sync.pendingOfKind('payment');
    expect(queued, isEmpty);
    final sent = await sync.outboxRow('pay-1');
    expect(asOrderId(sent!.payload), 100);
  });

  test('a status change on a slow line comes back queued instead of holding the cashier', () async {
    server.delay = const Duration(seconds: 2);
    final watch = Stopwatch()..start();
    final queued = await sync.sendOrQueue('POST', '/pos/orders/100/status', body: {'service_status': 'confirmed'}, label: 'x');
    expect(queued, isTrue);
    expect(watch.elapsedMilliseconds, lessThan(1500));
    await sync.flush();
    expect(await sync.pendingOutbox(), 0);
  });
}

int? asOrderId(String payload) => (jsonDecode(payload) as Map)['order_id'] as int?;

// SUMMARY
// Device-first order saving against a fake server: device numbers follow the server's last
// number and survive a resend, an order taken with the internet cut or on a slow line is saved
// at once and created on the server exactly once, a payment taken mid-upload follows its order,
// and a status change on a slow line returns queued instead of waiting.
