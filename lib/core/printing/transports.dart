import 'dart:typed_data';

import 'printer_settings.dart';
import 'receipt.dart';

/// Delivers ESC/POS bytes to a printer.
abstract class PrinterTransport {
  const PrinterTransport();

  Future<void> send(PrinterTarget target, Uint8List bytes);
}

/// Network printers listen on a raw TCP port, 9100 by default. USB-only
/// printers have no TCP path at all: they are driven through the spooler.
class PrinterException implements Exception {
  const PrinterException(this.message);

  final String message;

  @override
  String toString() => message;
}
