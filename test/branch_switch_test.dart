import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/db/database.dart';
import 'package:tabletrack_pos/core/session/session.dart';

void main() {
  late PosDatabase db;

  setUp(() => db = PosDatabase.memory());
  tearDown(() async => db.close());

  test('another branch drops the old branch setup and keeps the device settings', () async {
    await db.keepBranch('1:1');
    await db.writeKv('receipt_settings', '{"footer":"Cairo"}');
    await db.writeKv('device.profile', '{"code":"T1"}');
    await db.writeKv('lan.config', '{"hub":true}');

    await db.keepBranch('1:1');
    expect(await db.readKv('receipt_settings'), isNotNull);

    await db.keepBranch('1:2');
    expect(await db.readKv('receipt_settings'), isNull);
    expect(await db.readKv('device.profile'), '{"code":"T1"}');
    expect(await db.readKv('lan.config'), '{"hub":true}');
  });

  test('a till that never kept a branch keeps what it has on the first sign-in', () async {
    await db.writeKv('receipt_settings', '{"footer":"Cairo"}');
    await db.keepBranch('1:1');
    expect(await db.readKv('receipt_settings'), isNotNull);
  });

  test('only the restaurant admin works across branches', () {
    expect(Session(restaurantId: 4, roles: ['Admin_4']).isRestaurantAdmin, isTrue);
    expect(Session(restaurantId: 4, roles: ['Admin_5', 'Waiter_4']).isRestaurantAdmin, isFalse);
  });
}

// SUMMARY
// Checks that the till drops one branch's cached setup when it starts serving another branch while
// keeping its own device settings, and that only the restaurant admin counts as working across branches.
