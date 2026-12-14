import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';

import '../diag/trace.dart';

/// The browser store: sqlite compiled to wasm, persisted in the browser's own
/// storage through the drift worker. Same schema, same queries as the desktop
/// file; only the engine underneath changes.
QueryExecutor openPlatformDatabase() => LazyDatabase(() async {
  trace('db open start worker=${Uri.parse('drift_worker.js')} '
      'sqlite=${Uri.parse('sqlite3.wasm')}');
  final result = await WasmDatabase.open(
    databaseName: 'tabletrack_pos',
    sqlite3Uri: Uri.parse('sqlite3.wasm'),
    driftWorkerUri: Uri.parse('drift_worker.js'),
  );
  trace('db open done missing=${result.missingFeatures}');
  return result.resolvedExecutor;
});

/// A throwaway store for previews in the browser.
QueryExecutor openMemoryDatabase() => LazyDatabase(() async {
  final result = await WasmDatabase.open(
    databaseName: 'tabletrack_pos_memory',
    sqlite3Uri: Uri.parse('sqlite3.wasm'),
    driftWorkerUri: Uri.parse('drift_worker.js'),
  );
  return result.resolvedExecutor;
});

Future<void> clearBackupTarget(String path) => throw UnsupportedError('no local database in the browser');

Future<void> stageRestore(String path) => throw UnsupportedError('no local database in the browser');

Future<void> restartApp() => throw UnsupportedError('no local database in the browser');

// SUMMARY
// Browser database: sqlite on wasm through the drift worker; backup and restore are desktop only.
