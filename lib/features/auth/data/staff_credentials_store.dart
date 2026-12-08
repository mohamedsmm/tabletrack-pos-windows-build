import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart';

import '../../../core/db/database.dart';
import '../../../core/diag/trace.dart';
import '../../../core/storage/secure_store.dart';

/// The offline door: a slow local hash of each staff member's PIN, plus the
/// token they earned the last time they signed in online. The server never
/// sends a PIN or its hash.
///
/// Normally the rows live in the local database. On the web the drift engine
/// needs a worker and a wasm build that were hanging on first use, and the
/// sign-in path waited on it for ever, so the browser keeps the same rows as
/// JSON in the secure store (localStorage) instead. Same fields, same
/// behaviour, no drift.
class StaffCredentialsStore {
  StaffCredentialsStore(this._db, {this.secure});

  final PosDatabase _db;

  /// When set, rows are kept as JSON here instead of in the local database.
  final SecureStore? secure;

  static const _key = 'pos.staff_credentials';

  bool get _json => secure != null;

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

  // --- JSON rows (browser) ------------------------------------------------

  Future<Map<String, Map<String, dynamic>>> _readAll() async {
    final raw = await secure!.read(_key);
    if (raw == null || raw.isEmpty) return <String, Map<String, dynamic>>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return <String, Map<String, dynamic>>{};
      return decoded.map((key, value) => MapEntry(
            key.toString(),
            Map<String, dynamic>.from(value as Map),
          ));
    } catch (error) {
      trace('staff credentials unreadable: $error');
      return <String, Map<String, dynamic>>{};
    }
  }

  Future<void> _writeAll(Map<String, Map<String, dynamic>> rows) =>
      secure!.write(_key, jsonEncode(rows));

  StaffCredential _fromJson(Map<String, dynamic> row) => StaffCredential(
        userId: row['userId'] as int,
        name: (row['name'] ?? '').toString(),
        token: (row['token'] ?? '').toString(),
        pinHash: (row['pinHash'] ?? '').toString(),
        failedAttempts: (row['failedAttempts'] as int?) ?? 0,
        locked: row['locked'] == true,
        updatedAt: DateTime.tryParse((row['updatedAt'] ?? '').toString()) ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );

  Map<String, dynamic> _toJson(StaffCredential row) => <String, dynamic>{
        'userId': row.userId,
        'name': row.name,
        'token': row.token,
        'pinHash': row.pinHash,
        'failedAttempts': row.failedAttempts,
        'locked': row.locked,
        'updatedAt': row.updatedAt.toIso8601String(),
      };

  // --- public surface -----------------------------------------------------

  Future<void> save({
    required int userId,
    required String name,
    required String token,
    required String pinHash,
  }) async {
    if (_json) {
      trace('staff save json start');
      final rows = await _readAll();
      rows['$userId'] = <String, dynamic>{
        'userId': userId,
        'name': name,
        'token': token,
        'pinHash': pinHash,
        'failedAttempts': 0,
        'locked': false,
        'updatedAt': DateTime.now().toIso8601String(),
      };
      await _writeAll(rows);
      trace('staff save json done');
      return;
    }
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

  Future<StaffCredential?> byUser(int userId) async {
    if (_json) {
      final rows = await _readAll();
      final row = rows['$userId'];
      return row == null ? null : _fromJson(row);
    }
    return (_db.select(_db.staffCredentials)
          ..where((t) => t.userId.equals(userId)))
        .getSingleOrNull();
  }

  Future<List<StaffCredential>> all() async {
    if (_json) {
      final rows = await _readAll();
      return rows.values.map(_fromJson).toList();
    }
    return _db.select(_db.staffCredentials).get();
  }

  Future<int> registerFailure(int userId) async {
    final row = await byUser(userId);
    if (row == null) return 0;
    final attempts = row.failedAttempts + 1;
    if (_json) {
      final rows = await _readAll();
      final current = rows['$userId'];
      if (current != null) {
        current['failedAttempts'] = attempts;
        current['locked'] = attempts >= 5;
        await _writeAll(rows);
      }
      return attempts;
    }
    await (_db.update(_db.staffCredentials)..where((t) => t.userId.equals(userId)))
        .write(StaffCredentialsCompanion(
      failedAttempts: Value(attempts),
      locked: Value(attempts >= 5),
    ));
    return attempts;
  }

  Future<void> resetFailures(int userId) async {
    if (_json) {
      final rows = await _readAll();
      final current = rows['$userId'];
      if (current != null) {
        current['failedAttempts'] = 0;
        current['locked'] = false;
        await _writeAll(rows);
      }
      return;
    }
    await (_db.update(_db.staffCredentials)..where((t) => t.userId.equals(userId)))
        .write(const StaffCredentialsCompanion(
      failedAttempts: Value(0),
      locked: Value(false),
    ));
  }

  Future<void> forget(int userId) async {
    if (_json) {
      final rows = await _readAll();
      rows.remove('$userId');
      await _writeAll(rows);
      return;
    }
    await (_db.delete(_db.staffCredentials)..where((t) => t.userId.equals(userId))).go();
  }
}
