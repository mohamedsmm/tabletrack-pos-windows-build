import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/db/database.dart';
import 'package:tabletrack_pos/core/storage/secure_store.dart';
import 'package:tabletrack_pos/features/auth/data/staff_credentials_store.dart';

/// The browser keeps staff rows as JSON in the secure store instead of in the
/// drift database, because the local database was hanging the sign-in path.
/// These checks pin that JSON path to the same behaviour as the table.
void main() {
  late PosDatabase db;
  late MemorySecureStore store;
  late StaffCredentialsStore credentials;

  setUp(() {
    db = PosDatabase.openMemory();
    store = MemorySecureStore();
    credentials = StaffCredentialsStore(db, secure: store);
  });

  test('save then read back', () async {
    await credentials.save(
      userId: 10,
      name: 'كاشير تجريبي',
      token: 'tok-1',
      pinHash: 'hash-1',
    );
    final row = await credentials.byUser(10);
    expect(row, isNotNull);
    expect(row!.name, 'كاشير تجريبي');
    expect(row.token, 'tok-1');
    expect(row.failedAttempts, 0);
    expect(row.locked, isFalse);
    expect((await credentials.all()).length, 1);
  });

  test('rows survive a new store over the same secure storage', () async {
    await credentials.save(userId: 11, name: 'كريم', token: 'tok-2', pinHash: 'h2');
    final reopened = StaffCredentialsStore(db, secure: store);
    expect((await reopened.byUser(11))?.token, 'tok-2');
  });

  test('five failures lock the account and a reset clears them', () async {
    await credentials.save(userId: 12, name: 'سامي', token: 't', pinHash: 'h');
    for (var i = 1; i <= 5; i++) {
      expect(await credentials.registerFailure(12), i);
    }
    expect((await credentials.byUser(12))!.locked, isTrue);
    await credentials.resetFailures(12);
    final row = await credentials.byUser(12);
    expect(row!.failedAttempts, 0);
    expect(row.locked, isFalse);
  });

  test('forget removes only that user', () async {
    await credentials.save(userId: 1, name: 'أ', token: 't1', pinHash: 'h1');
    await credentials.save(userId: 2, name: 'ب', token: 't2', pinHash: 'h2');
    await credentials.forget(1);
    expect(await credentials.byUser(1), isNull);
    expect(await credentials.byUser(2), isNotNull);
  });
}
