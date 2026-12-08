import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/api/api_client.dart';
import 'package:tabletrack_pos/core/db/database.dart';
import 'package:tabletrack_pos/core/session/session.dart';
import 'package:tabletrack_pos/core/sync/sync_service.dart';

void main() {
  late PosDatabase db;
  late SyncService sync;

  setUp(() {
    db = PosDatabase.memory();
    sync = SyncService(db, ApiClient(), () => Session(deviceId: 'POS-TEST'));
  });

  tearDown(() async => db.close());

  test('re-queueing the same outbox uuid does not duplicate the work', () async {
    for (var attempt = 0; attempt < 3; attempt++) {
      await sync.queueOutbox(kind: 'audit', uuid: 'uuid-1', payload: {'a': 1});
    }
    expect(await sync.pendingOutbox(), 1);
  });

  test('different outbox uuids queue separately', () async {
    await sync.queueOutbox(kind: 'audit', uuid: 'uuid-1', payload: {'a': 1});
    await sync.queueOutbox(kind: 'audit', uuid: 'uuid-2', payload: {'a': 2});
    expect(await sync.pendingOutbox(), 2);
  });

  test('re-queueing an offline order keeps one row for that uuid', () async {
    final createdAt = DateTime(2026, 12, 8, 14, 0);
    for (var attempt = 0; attempt < 3; attempt++) {
      await sync.queueOfflineOrder(
        uuid: 'order-1',
        payload: {'total': '466.03'},
        tempNumber: 'T-1',
        userId: 1,
        userName: 'أحمد',
        createdAt: createdAt,
      );
    }
    expect(await sync.pendingOrders(), 1);
  });

  test('audit events keep their client uuid so a retry does not duplicate', () async {
    await sync.queueAudit(action: 'void_item', clientUuid: 'audit-1');
    await sync.queueAudit(action: 'void_item', clientUuid: 'audit-1');
    expect(await sync.pendingAudit(), 1);
  });
}
