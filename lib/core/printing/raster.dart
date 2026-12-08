import 'dart:typed_data';

/// A one-bit bitmap: one bit per dot, rows top to bottom, bits packed most
/// significant first. This is the shape ESC/POS `GS v 0` wants.
class DotBitmap {
  DotBitmap({
    required this.widthDots,
    required this.heightDots,
    required this.bits,
  }) : assert(bits.length == rowBytesFor(widthDots) * heightDots);

  final int widthDots;
  final int heightDots;

  /// `rowBytes * heightDots` bytes.
  final Uint8List bits;

  static int rowBytesFor(int widthDots) => (widthDots + 7) >> 3;

  int get rowBytes => rowBytesFor(widthDots);

  bool dotAt(int x, int y) {
    final index = y * rowBytes + (x >> 3);
    return (bits[index] >> (7 - (x & 7))) & 1 == 1;
  }
}

/// Turns a rendered RGBA image into dots: anything darker than [threshold] is
/// ink. Text renders anti-aliased, so the threshold is what keeps thin Arabic
/// strokes from dropping out on a 203dpi head.
DotBitmap bitmapFromRgba(
  Uint8List rgba,
  int widthDots,
  int heightDots, {
  int threshold = 160,
}) {
  final rowBytes = DotBitmap.rowBytesFor(widthDots);
  final bits = Uint8List(rowBytes * heightDots);
  for (var y = 0; y < heightDots; y++) {
    for (var x = 0; x < widthDots; x++) {
      final offset = (y * widthDots + x) * 4;
      final alpha = rgba[offset + 3];
      final luminance = alpha == 0
          ? 255
          : (rgba[offset] * 299 +
                    rgba[offset + 1] * 587 +
                    rgba[offset + 2] * 114) ~/
                1000;
      if (luminance < threshold) {
        bits[y * rowBytes + (x >> 3)] |= 0x80 >> (x & 7);
      }
    }
  }
  return DotBitmap(widthDots: widthDots, heightDots: heightDots, bits: bits);
}

/// `GS v 0` raster data, banded so a long receipt streams instead of arriving
/// as one huge command.
///
/// Layout: `1D 76 30 00 xL xH yL yH <rowBytes * bandHeight bytes>`, repeated per
/// band. Every band carries its own header, which is what lets the printer start
/// firing the head before the last band is on the wire.
Uint8List encodeRaster(DotBitmap bitmap, {int bandHeight = 128}) {
  if (bitmap.heightDots == 0 || bitmap.widthDots == 0) {
    return Uint8List(0);
  }
  final rowBytes = bitmap.rowBytes;
  final bands = (bitmap.heightDots + bandHeight - 1) ~/ bandHeight;
  final out = BytesBuilder(copy: false);
  for (var band = 0; band < bands; band++) {
    final startRow = band * bandHeight;
    final rows = (bitmap.heightDots - startRow).clamp(0, bandHeight);
    out.add(<int>[
      0x1D, 0x76, 0x30, 0x00, // GS v 0, normal density
      rowBytes & 0xFF, (rowBytes >> 8) & 0xFF,
      rows & 0xFF, (rows >> 8) & 0xFF,
    ]);
    final start = startRow * rowBytes;
    out.add(bitmap.bits.sublist(start, start + rows * rowBytes));
  }
  return out.toBytes();
}

/// The whole print job for a raster receipt: init, the image bands, feed, cut.
Uint8List wrapRasterJob(
  Uint8List raster, {
  int feedLines = 4,
  bool cut = true,
}) {
  final out = BytesBuilder(copy: false);
  out.add(<int>[0x1B, 0x40]); // init
  out.add(<int>[0x1B, 0x61, 0x00]); // left align: the image owns the layout
  out.add(raster);
  out.add(<int>[0x1B, 0x64, feedLines]); // feed
  if (cut) out.add(<int>[0x1D, 0x56, 0x42, 0x00]); // partial cut
  return out.toBytes();
}
