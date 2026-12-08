import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart';

import '../../../core/db/database.dart';

/// The offline door: a slow local hash of each staff member's PIN, plus the
/// token they earned the last time they signed in online. The server never
/// sends a PIN or its hash.
class StaffCredentialsStore {
  StaffCredentialsStore(this._db);

  final PosDatabase _db;

  static Future<String> hashPin({
    required String pin,
    required String machinePublicId,
    required int userId,
  }) async {
    final pbkdf2 = Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: 200000, bits: 256);
    final key = await pbkdf2.deriveKeyFromPassword(
      password: pin,
      nonce: utf8.encode('$machinePublicId:$userId'),
    );
    return base64.encode(await key.extractBytes());
  }

  Future<void> save({
    required int userId,
    required String name,
    required String token,
    required String pinHash,
  }) async {
    await _db.into(_db.staffCredentials).insertOnConflictUpdate(
          StaffCredentialsCompanion.insert(
            userId: Value(userId),
            name: name,
            token: token,
            pinHash: pinHash,
            failedAttempts: const Value(0),
            locked: const Value(false),
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<StaffCredential?> byUser(int userId) => (_db.select(_db.staffCredentials)
        ..where((t) => t.userId.equals(userId)))
      .getSingleOrNull();

  Future<List<StaffCredential>> all() => _db.select(_db.staffCredentials).get();

  Future<int> registerFailure(int userId) async {
    final row = await byUser(userId);
    if (row == null) return 0;
    final attempts = row.failedAttempts + 1;
    await (_db.update(_db.staffCredentials)..where((t) => t.userId.equals(userId)))
        .write(StaffCredentialsCompanion(
      failedAttempts: Value(attempts),
      locked: Value(attempts >= 5),
    ));
    return attempts;
  }

  Future<void> resetFailures(int userId) async {
    await (_db.update(_db.staffCredentials)..where((t) => t.userId.equals(userId)))
        .write(const StaffCredentialsCompanion(
      failedAttempts: Value(0),
      locked: Value(false),
    ));
  }

  Future<void> forget(int userId) async {
    await (_db.delete(_db.staffCredentials)..where((t) => t.userId.equals(userId))).go();
  }
}
