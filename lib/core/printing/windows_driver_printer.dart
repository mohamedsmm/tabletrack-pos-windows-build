import 'dart:ffi';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'raster.dart';

final class _DocInfo extends Struct {
  @Int32()
  external int size;
  external Pointer<Utf16> docName;
  external Pointer<Utf16> output;
  external Pointer<Utf16> datatype;
  @Uint32()
  external int flags;
}

typedef _CreateDcNative = IntPtr Function(Pointer<Utf16>, Pointer<Utf16>, Pointer<Utf16>, Pointer<Void>);
typedef _CreateDc = int Function(Pointer<Utf16>, Pointer<Utf16>, Pointer<Utf16>, Pointer<Void>);
typedef _StartDocNative = Int32 Function(IntPtr, Pointer<_DocInfo>);
typedef _StartDoc = int Function(int, Pointer<_DocInfo>);
typedef _DcNative = Int32 Function(IntPtr);
typedef _Dc = int Function(int);
typedef _CapsNative = Int32 Function(IntPtr, Int32);
typedef _Caps = int Function(int, int);
typedef _StretchNative = Int32 Function(
    IntPtr, Int32, Int32, Int32, Int32, Int32, Int32, Int32, Int32, Pointer<Uint8>, Pointer<Uint8>, Uint32, Uint32);
typedef _Stretch = int Function(int, int, int, int, int, int, int, int, int, Pointer<Uint8>, Pointer<Uint8>, int, int);

const _horzRes = 8;
const _vertRes = 10;
const _logPixelsX = 88;
const _srcCopy = 0x00CC0020;
// The receipt is drawn for a 203 dpi thermal head; the driver scales it to its own resolution.
const _receiptDpi = 203;

Future<String?> printBitmapThroughDriver(String queue, DotBitmap bitmap) =>
    Isolate.run(() => _print(queue, bitmap.widthDots, bitmap.heightDots, bitmap.bits));

String? _print(String queue, int width, int height, Uint8List bits) {
  final gdi = DynamicLibrary.open('gdi32.dll');
  final createDc = gdi.lookupFunction<_CreateDcNative, _CreateDc>('CreateDCW');
  final startDoc = gdi.lookupFunction<_StartDocNative, _StartDoc>('StartDocW');
  final startPage = gdi.lookupFunction<_DcNative, _Dc>('StartPage');
  final endPage = gdi.lookupFunction<_DcNative, _Dc>('EndPage');
  final endDoc = gdi.lookupFunction<_DcNative, _Dc>('EndDoc');
  final deleteDc = gdi.lookupFunction<_DcNative, _Dc>('DeleteDC');
  final caps = gdi.lookupFunction<_CapsNative, _Caps>('GetDeviceCaps');
  final stretch = gdi.lookupFunction<_StretchNative, _Stretch>('StretchDIBits');

  return using((arena) {
    final dc = createDc(nullptr, queue.toNativeUtf16(allocator: arena), nullptr, nullptr);
    if (dc == 0) return 'تعذر فتح الطابعة "$queue". تأكد أنها مثبتة وتعمل.';
    try {
      final doc = arena<_DocInfo>();
      doc.ref
        ..size = sizeOf<_DocInfo>()
        ..docName = 'POS'.toNativeUtf16(allocator: arena)
        ..output = nullptr
        ..datatype = nullptr
        ..flags = 0;
      if (startDoc(dc, doc) <= 0) return 'رفضت الطابعة "$queue" بدء الطباعة.';
      final scale = caps(dc, _logPixelsX) / _receiptDpi;
      final pageWidth = caps(dc, _horzRes);
      final destWidth = (width * scale).round().clamp(1, pageWidth);
      final rowsPerPage = (caps(dc, _vertRes) / scale).floor().clamp(1, height);
      final rowBytes = DotBitmap.rowBytesFor(width);
      // A DIB row must start on a 4-byte boundary.
      final stride = (rowBytes + 3) & ~3;
      try {
        for (var top = 0; top < height; top += rowsPerPage) {
          final rows = (height - top).clamp(1, rowsPerPage);
          final slice = arena<Uint8>(stride * rows);
          final sliceBytes = slice.asTypedList(stride * rows)..fillRange(0, stride * rows, 0);
          for (var row = 0; row < rows; row++) {
            final from = (top + row) * rowBytes;
            sliceBytes.setRange(row * stride, row * stride + rowBytes, bits, from);
          }
          final info = arena<Uint8>(48);
          final view = info.asTypedList(48)..fillRange(0, 48, 0);
          final data = ByteData.sublistView(view);
          data
            ..setUint32(0, 40, Endian.little)
            ..setInt32(4, width, Endian.little)
            ..setInt32(8, -rows, Endian.little)
            ..setUint16(12, 1, Endian.little)
            ..setUint16(14, 1, Endian.little)
            ..setUint32(20, stride * rows, Endian.little);
          // Palette: a clear dot is white paper, a set dot is black ink.
          view.setAll(40, const [0xFF, 0xFF, 0xFF, 0, 0, 0, 0, 0]);
          startPage(dc);
          final drawn = stretch(dc, 0, 0, destWidth, (rows * scale).round(), 0, 0, width, rows, slice, info, 0, _srcCopy);
          endPage(dc);
          if (drawn == 0) return 'لم تكتمل الطباعة على "$queue".';
        }
      } finally {
        endDoc(dc);
      }
      return null;
    } finally {
      deleteDc(dc);
    }
  });
}

// SUMMARY
// Prints a rendered receipt bitmap on any installed Windows printer through its own driver
// (inkjet, laser or thermal), scaled from the 203 dpi receipt and split across pages when long.
