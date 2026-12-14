import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'printer_settings.dart';
import 'receipt.dart';
import 'transports.dart';
import 'raster.dart';
import 'windows_driver_printer.dart';
import 'windows_raw_printer.dart';

class NetworkPrinterTransport extends PrinterTransport {
  const NetworkPrinterTransport({this.timeout = const Duration(seconds: 6)});

  final Duration timeout;

  @override
  Future<void> send(PrinterTarget target, Uint8List bytes) async {
    final host = target.host;
    if (host == null || host.isEmpty) {
      throw const PrinterException('لم يتم إدخال عنوان الشبكة للطابعة.');
    }
    final socket = await Socket.connect(host, target.port, timeout: timeout);
    try {
      socket.add(bytes);
      await socket.flush().timeout(timeout);
    } finally {
      await socket.close();
      socket.destroy();
    }
  }
}

/// USB thermal printers are installed as a Windows print queue. Sending a raw
/// job to that queue is the only supported path: the spooler hands the bytes to
/// the vendor driver, which talks to the device.
class WindowsSpoolerTransport extends PrinterTransport {
  const WindowsSpoolerTransport();

  @override
  Future<void> send(PrinterTarget target, Uint8List bytes) async {
    if (!Platform.isWindows) {
      throw const PrinterException('طباعة USB متاحة على ويندوز فقط.');
    }
    final queue = target.queueName;
    if (queue == null || queue.isEmpty) {
      throw const PrinterException(
        'لم يتم اختيار طابعة USB من قائمة الطابعات المثبتة.',
      );
    }
    final failure = await sendRawToWindowsPrinter(queue, bytes);
    if (failure != null) throw PrinterException(failure);
  }
}

Future<void> printThroughDriver(PrinterTarget target, DotBitmap bitmap) async {
  final queue = target.queueName;
  if (!Platform.isWindows || target.connection != PrinterConnection.usb || queue == null || queue.isEmpty) {
    throw const PrinterException('الطباعة عبر تعريف ويندوز تحتاج طابعة مثبتة على هذا الجهاز: اختر الاتصال USB ثم الطابعة.');
  }
  final failure = await printBitmapThroughDriver(queue, bitmap);
  if (failure != null) throw PrinterException(failure);
}

/// Writes the bytes to a file so a receipt can be inspected without hardware.
class FilePrinterTransport extends PrinterTransport {
  const FilePrinterTransport();

  @override
  Future<void> send(PrinterTarget target, Uint8List bytes) async {
    final path = target.filePath;
    if (path == null || path.isEmpty) {
      throw const PrinterException('لم يتم تحديد مسار الملف.');
    }
    final file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
  }
}

/// The printer queues installed on this Windows machine, so the settings screen
/// offers the real names instead of a typed string.
Future<List<String>> listWindowsPrinters() async {
  if (!Platform.isWindows) return const <String>[];
  try {
    final result = await Process.run('powershell.exe', <String>[
      '-NoProfile',
      '-NonInteractive',
      '-Command',
      'Get-Printer | Select-Object -ExpandProperty Name',
    ]).timeout(const Duration(seconds: 10));
    if (result.exitCode != 0) return const <String>[];
    return '${result.stdout}'
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  } on ProcessException {
    return const <String>[];
  } on TimeoutException {
    return const <String>[];
  }
}

/// A printing failure with a message that can be shown to the cashier.

/// The transport a printer setting asks for on a device that has sockets,
/// files and a spooler.
PrinterTransport transportFor(PrinterConnection connection) =>
    switch (connection) {
      PrinterConnection.network => const NetworkPrinterTransport(),
      PrinterConnection.usb => const WindowsSpoolerTransport(),
      PrinterConnection.file => const FilePrinterTransport(),
    };
