import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../api/api_exception.dart';
import '../diag/trace.dart';
import 'database.dart';

/// Keeps the last server answer for the setup the till needs before it can sell
/// (order types, tax settings, tables), so a till started without internet
/// still opens on real data.
class KvCache {
  KvCache(this._db);

  final PosDatabase _db;

  /// Online: returns the fresh answer and remembers it. Offline: returns the
  /// remembered one, or rethrows when there is none yet.
  Future<dynamic> fetch(String key, Future<dynamic> Function() load) async {
    try {
      final fresh = await load();
      await write(key, fresh);
      return fresh;
    } on ApiException catch (error) {
      if (!error.isOffline) rethrow;
      final cached = await read(key);
      if (cached == null) rethrow;
      return cached;
    }
  }

  Future<dynamic> read(String key) async {
    if (kIsWeb) return null;
    try {
      final row =
          await (_db.select(_db.kvEntries)..where((t) => t.key.equals(key)))
              .getSingleOrNull()
              .timeout(const Duration(seconds: 3));
      return row == null ? null : jsonDecode(row.value);
    } catch (error) {
      trace('kv read $key failed: $error');
      return null;
    }
  }

  Future<void> write(String key, Object? value) async {
    if (kIsWeb) return;
    try {
      await _db
          .into(_db.kvEntries)
          .insertOnConflictUpdate(
            KvEntriesCompanion.insert(
              key: key,
              value: jsonEncode(value),
              updatedAt: DateTime.now(),
            ),
          )
          .timeout(const Duration(seconds: 3));
    } catch (error) {
      trace('kv write $key failed: $error');
    }
  }
}
