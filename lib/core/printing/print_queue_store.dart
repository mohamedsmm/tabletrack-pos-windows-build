// Picks the queue store the running platform can actually write: a file on a
// device, nothing in a browser tab.
export 'print_queue_store_io.dart'
    if (dart.library.js_interop) 'print_queue_store_web.dart';
