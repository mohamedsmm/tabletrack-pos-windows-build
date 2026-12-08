/// Picks the printer transport the running platform can actually deliver:
/// sockets, files and the Windows spooler on a device, a clear refusal in a
/// browser tab.
export 'transports_io.dart' if (dart.library.js_interop) 'transports_web.dart';
