import 'dart:typed_data';

import 'print_queue.dart';
import 'printer_settings.dart';
import 'raster.dart';
import 'receipt.dart';
import 'receipt_rasterizer.dart';
import 'transports_platform.dart';

/// Turns a document into the bytes the printer receives, then sends them.
///
/// Raster is the default: the paper then shows the receipt exactly as it was
/// designed, on any ESC/POS printer, with no dependence on its code pages or its
/// Arabic firmware. Text mode stays available for speed.
class PrinterService {
  PrinterService({
    this.rasterizer = const ReceiptRasterizer(),
    PrintQueue? queue,
  }) : queue = queue ?? PrintQueue();

  final ReceiptRasterizer rasterizer;
  final PrintQueue queue;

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

  // A test print passes retry: false, so a wrong address is reported instead of retried in the background.
  Future<void> print(
    PrinterSettings settings,
    ReceiptDocument document, {
    bool retry = true,
    bool openDrawer = false,
  }) async {
    if (settings.mode == PrintMode.driver) {
      final bitmap = await rasterizer.render(document);
      for (var copy = 0; copy < settings.copies.clamp(1, 3); copy++) {
        await printThroughDriver(settings.toTarget(), bitmap);
      }
      return;
    }
    final single = await bytesFor(settings, document);
    final bytes = Uint8List.fromList([
      for (var copy = 0; copy < settings.copies.clamp(1, 3); copy++) ...single,
      // ESC p: pulse the drawer wired to the printer's kick port.
      if (openDrawer) ...const [0x1B, 0x70, 0x00, 0x19, 0xFA],
    ]);
    final target = settings.toTarget();
    if (!retry) return transportFor(target.connection).send(target, bytes);
    await queue.send(target, bytes);
  }
}
