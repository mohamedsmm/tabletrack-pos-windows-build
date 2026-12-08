import 'package:flutter/foundation.dart';

final Stopwatch _sinceBoot = Stopwatch()..start();

/// Prints one line per step of a flow to the browser console, stamped with the
/// milliseconds since the app started. Used to find the await that never
/// returns on the web after a cashier signs in.
void trace(String step) {
  debugPrint('[pos-trace] +${_sinceBoot.elapsedMilliseconds}ms $step');
}
