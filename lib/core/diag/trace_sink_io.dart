import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

File? _file;
final List<String> _early = [];

void writeTrace(String line) {
  final file = _file;
  if (file == null) {
    if (_early.isEmpty) _openFile();
    _early.add(line);
    return;
  }
  _append(file, line);
}

Future<void> _openFile() async {
  try {
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, 'pos-trace.log'));
    // A till runs for months: the log starts over past 2 MB instead of filling the disk.
    if (file.existsSync() && file.lengthSync() > 2 << 20) file.writeAsStringSync('');
    _file = file;
    for (final line in _early) {
      _append(file, line);
    }
    _early.clear();
  } catch (_) {
    _early.clear();
  }
}

void _append(File file, String line) {
  try {
    file.writeAsStringSync('$line\n', mode: FileMode.append);
  } catch (_) {
    // A locked log file must never break a sale.
  }
}

// SUMMARY
// Desktop log writer: appends trace lines to pos-trace.log in the app's support folder,
// holding the first lines until the folder is known and starting over past 2 MB.
