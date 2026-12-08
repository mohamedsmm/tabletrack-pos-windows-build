import 'dart:ffi';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

final class _DocInfo1 extends Struct {
  external Pointer<Utf16> docName;
  external Pointer<Utf16> outputFile;
  external Pointer<Utf16> datatype;
}

typedef _OpenNative = Int32 Function(Pointer<Utf16>, Pointer<IntPtr>, Pointer<Void>);
typedef _Open = int Function(Pointer<Utf16>, Pointer<IntPtr>, Pointer<Void>);
typedef _StartDocNative = Uint32 Function(IntPtr, Uint32, Pointer<_DocInfo1>);
typedef _StartDoc = int Function(int, int, Pointer<_DocInfo1>);
typedef _WriteNative = Int32 Function(IntPtr, Pointer<Uint8>, Uint32, Pointer<Uint32>);
typedef _Write = int Function(int, Pointer<Uint8>, int, Pointer<Uint32>);
typedef _HandleNative = Int32 Function(IntPtr);
typedef _Handle = int Function(int);

Future<String?> sendRawToWindowsPrinter(String queue, Uint8List bytes) =>
    Isolate.run(() => _send(queue, bytes));

String? _send(String queue, Uint8List bytes) {
  final spooler = DynamicLibrary.open('winspool.drv');
  final open = spooler.lookupFunction<_OpenNative, _Open>('OpenPrinterW');
  final startDoc = spooler.lookupFunction<_StartDocNative, _StartDoc>('StartDocPrinterW');
  final startPage = spooler.lookupFunction<_HandleNative, _Handle>('StartPagePrinter');
  final write = spooler.lookupFunction<_WriteNative, _Write>('WritePrinter');
  final endPage = spooler.lookupFunction<_HandleNative, _Handle>('EndPagePrinter');
  final endDoc = spooler.lookupFunction<_HandleNative, _Handle>('EndDocPrinter');
  final close = spooler.lookupFunction<_HandleNative, _Handle>('ClosePrinter');

  return using((arena) {
    final handle = arena<IntPtr>();
    if (open(queue.toNativeUtf16(allocator: arena), handle, nullptr) == 0) {
      return 'تعذر فتح الطابعة "$queue". تأكد أنها مثبتة وتعمل.';
    }
    final printer = handle.value;
    try {
      final doc = arena<_DocInfo1>();
      doc.ref
        ..docName = 'POS'.toNativeUtf16(allocator: arena)
        ..outputFile = nullptr
        // RAW hands the ESC/POS bytes to the device untouched instead of asking the driver to render them.
        ..datatype = 'RAW'.toNativeUtf16(allocator: arena);
      if (startDoc(printer, 1, doc) == 0) return 'رفضت الطابعة "$queue" بدء الطباعة.';
      try {
        startPage(printer);
        final data = arena<Uint8>(bytes.length);
        data.asTypedList(bytes.length).setAll(0, bytes);
        final written = arena<Uint32>();
        if (write(printer, data, bytes.length, written) == 0 || written.value != bytes.length) {
          return 'لم تكتمل الطباعة على "$queue".';
        }
        endPage(printer);
      } finally {
        endDoc(printer);
      }
      return null;
    } finally {
      close(printer);
    }
  });
}

// SUMMARY
// Sends ESC/POS bytes straight to an installed Windows printer through the
// print spooler, off the UI thread, and returns a readable error or null.
