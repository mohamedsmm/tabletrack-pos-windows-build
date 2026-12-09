import 'package:flutter/foundation.dart';

import 'trace_sink_io.dart' if (dart.library.js_interop) 'trace_sink_web.dart';

void trace(String step) {
  final line = '${DateTime.now().toIso8601String()} $step';
  debugPrint('[pos-trace] $line');
  writeTrace(line);
}

// SUMMARY
// One line per step of a flow, stamped with the time, printed to the console and kept in
// pos-trace.log on desktop so a failure on a till can be read after the fact.
