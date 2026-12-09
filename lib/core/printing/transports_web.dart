import 'dart:typed_data';

import 'printer_settings.dart';
import 'raster.dart';
import 'receipt.dart';
import 'transports.dart';

/// A browser tab has no socket to a thermal printer and no spooler, so the
/// transport says so plainly instead of pretending the job went out.
class UnsupportedPrinterTransport extends PrinterTransport {
  const UnsupportedPrinterTransport();

  @override
  Future<void> send(PrinterTarget target, Uint8List bytes) async {
    throw const PrinterException(
      'الطباعة المباشرة تحتاج إلى جهاز كاشير (ويندوز أو أندرويد)، فالمتصفح لا يصل إلى الطابعة.',
    );
  }
}

PrinterTransport transportFor(PrinterConnection connection) =>
    const UnsupportedPrinterTransport();

Future<void> printThroughDriver(PrinterTarget target, DotBitmap bitmap) =>
    const UnsupportedPrinterTransport().send(target, Uint8List(0));

/// Nothing to list from a browser.
Future<List<String>> listWindowsPrinters() async => const <String>[];
