import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The desktop and mobile store: a real file in the app's support directory,
/// opened off the UI isolate.
QueryExecutor openPlatformDatabase() => LazyDatabase(() async {
  final dir = await getApplicationSupportDirectory();
  final file = File(p.join(dir.path, 'tabletrack_pos.sqlite'));
  await file.parent.create(recursive: true);
  return NativeDatabase.createInBackground(file);
});

/// A throwaway store for tests and previews.
QueryExecutor openMemoryDatabase() => NativeDatabase.memory();
