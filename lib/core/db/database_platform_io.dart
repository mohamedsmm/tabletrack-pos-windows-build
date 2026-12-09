import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The desktop and mobile store: a real file in the app's support directory,
/// opened off the UI isolate.
QueryExecutor openPlatformDatabase() => LazyDatabase(() async {
  final file = await _databaseFile();
  await file.parent.create(recursive: true);
  await _applyStagedRestore(file);
  return NativeDatabase.createInBackground(file);
});

/// A throwaway store for tests and previews.
QueryExecutor openMemoryDatabase() => NativeDatabase.memory();

Future<File> _databaseFile() async {
  final dir = await getApplicationSupportDirectory();
  return File(p.join(dir.path, 'tabletrack_pos.sqlite'));
}

// VACUUM INTO refuses to write over an existing file.
Future<void> clearBackupTarget(String path) async {
  final target = File(path);
  if (await target.exists()) await target.delete();
}

// The open database cannot be replaced, so the copy waits beside it until the next start.
Future<void> stageRestore(String path) async {
  final source = File(path);
  final bytes = await source.readAsBytes();
  final header = ascii.decode(bytes.take(15).toList(), allowInvalid: true);
  if (header != 'SQLite format 3' || !_mentions(bytes, 'outbox_entries')) {
    throw const FormatException('الملف المختار ليس نسخة احتياطية من قاعدة بيانات TableTrack POS.');
  }
  final live = await _databaseFile();
  await source.copy('${live.path}.restore');
}

bool _mentions(List<int> bytes, String word) {
  final needle = ascii.encode(word);
  outer:
  for (var i = 0; i + needle.length <= bytes.length; i++) {
    for (var j = 0; j < needle.length; j++) {
      if (bytes[i + j] != needle[j]) continue outer;
    }
    return true;
  }
  return false;
}

Future<void> _applyStagedRestore(File live) async {
  final staged = File('${live.path}.restore');
  if (!await staged.exists()) return;
  // The replaced database is kept, so a wrong pick can still be undone by hand.
  if (await live.exists()) await live.copy('${live.path}.before-restore');
  for (final suffix in ['-wal', '-shm']) {
    final side = File('${live.path}$suffix');
    if (await side.exists()) await side.delete();
  }
  await staged.rename(live.path);
}

Future<void> restartApp() async {
  await Process.start(Platform.resolvedExecutable, const [], mode: ProcessStartMode.detached);
  exit(0);
}

// SUMMARY
// Desktop database file: opens tabletrack_pos.sqlite in the support folder, applies a restore
// staged from a backup before opening, clears a backup target and restarts the app.
