import 'dart:typed_data';

import 'printer_settings.dart';
import 'raster.dart';
import 'receipt.dart';
import 'receipt_rasterizer.dart';
import 'transports.dart';
import 'transports_platform.dart';

/// Turns a document into the bytes the printer receives, then sends them.
///
/// Raster is the default: the paper then shows the receipt exactly as it was
/// designed, on any ESC/POS printer, with no dependence on its code pages or its
/// Arabic firmware. Text mode stays available for speed.
class PrinterService {
  const PrinterService({this.rasterizer = const ReceiptRasterizer()});

  final ReceiptRasterizer rasterizer;

  Future<Uint8List> bytesFor(
    PrinterSettings settings,
    ReceiptDocument document,
  ) async {
    if (settings.mode == PrintMode.text) {
      return document.toEscPos();
    }
    final bitmap = await rasterizer.render(document);
    return wrapRasterJob(encodeRaster(bitmap));
  }

  Future<void> print(PrinterSettings settings, ReceiptDocument document) async {
    final bytes = await bytesFor(settings, document);
    final target = settings.toTarget();
    await transportFor(target.connection).send(target, bytes);
  }
}
