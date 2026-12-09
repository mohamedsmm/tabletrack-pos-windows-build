import 'dart:convert';
import 'dart:io';

import '../diag/trace.dart';
import 'print_queue.dart';

/// Keeps the waiting print jobs in a file in the app's own data folder.
class FilePrintQueueStore extends PrintQueueStore {
  const FilePrintQueueStore(this.path);

  final String path;

  @override
  Future<List<Map<String, dynamic>>> load() async {
    try {
      final file = File(path);
      if (!await file.exists()) return const [];
      final raw = jsonDecode(await file.readAsString());
      if (raw is! List) return const [];
      return [
        for (final item in raw)
          if (item is Map) Map<String, dynamic>.from(item),
      ];
    } catch (error) {
      trace('print queue load failed: $error');
      return const [];
    }
  }

  @override
  Future<void> save(List<Map<String, dynamic>> jobs) async {
    try {
      final file = File(path);
      await file.parent.create(recursive: true);
      await file.writeAsString(jsonEncode(jobs));
    } catch (error) {
      trace('print queue save failed: $error');
    }
  }
}
