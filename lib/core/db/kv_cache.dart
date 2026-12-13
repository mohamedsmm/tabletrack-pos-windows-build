import 'dart:async';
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

  /// Keys whose saved answer changed after the page already showed the old one.
  static final changes = StreamController<String>.broadcast();

  // A slow line must never hold a page: the saved answer shows at once and the fresh one replaces it.
  static const _patience = Duration(milliseconds: 700);

  Future<dynamic> fetch(String key, Future<dynamic> Function() load) async {
    final cached = await read(key);
    final fresh = _loadAndKeep(key, load, cached);
    if (cached == null) return fresh;
    // The page already has the saved answer; a late failure only means it stays.
    unawaited(fresh.then<void>((_) {}, onError: (Object error) => trace('kv refresh $key failed: $error')));
    try {
      return await fresh.timeout(_patience);
    } on TimeoutException {
      return cached;
    } on ApiException catch (error) {
      if (!error.isOffline) rethrow;
      return cached;
    }
  }

  // Waits for the server however long it takes; the saved answer is used only when there is no connection.
  Future<dynamic> refresh(String key, Future<dynamic> Function() load) async {
    final cached = await read(key);
    try {
      return await _loadAndKeep(key, load, cached);
    } on ApiException catch (error) {
      if (!error.isOffline || cached == null) rethrow;
      return cached;
    }
  }

  Future<dynamic> _loadAndKeep(String key, Future<dynamic> Function() load, Object? cached) async {
    final answer = await load();
    await write(key, answer);
    if (cached != null && jsonEncode(answer) != jsonEncode(cached)) changes.add(key);
    return answer;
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
