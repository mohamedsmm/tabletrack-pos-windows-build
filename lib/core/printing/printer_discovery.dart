export 'printer_discovery_io.dart' if (dart.library.js_interop) 'printer_discovery_web.dart';

class FoundPrinter {
  const FoundPrinter.usb({required this.name, required String this.usbPort, this.queue}) : host = null;

  const FoundPrinter.network(String this.host)
      : name = host,
        usbPort = null,
        queue = null;

  final String name;
  final String? usbPort;

  // The Windows queue on this USB port; null when the printer was plugged in with no driver set up.
  final String? queue;
  final String? host;

  bool get isNetwork => host != null;
}

// SUMMARY
// A printer found by the automatic search: either a USB printer with its port and Windows queue,
// or a network printer answering on its address. The search itself lives in the platform file.
