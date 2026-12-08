import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'printer_settings.dart';
import 'receipt.dart';
import 'transports.dart';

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
    final temp = File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}'
      'pos-print-${DateTime.now().microsecondsSinceEpoch}.bin',
    );
    await temp.writeAsBytes(bytes, flush: true);
    try {
      final result = await Process.run('powershell.exe', <String>[
        '-NoProfile',
        '-NonInteractive',
        '-ExecutionPolicy',
        'Bypass',
        '-Command',
        rawPrintScript(queue, temp.path),
      ]).timeout(const Duration(seconds: 20));
      if (result.exitCode != 0) {
        throw PrinterException(_describeFailure(result));
      }
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  }

  static String _describeFailure(ProcessResult result) {
    final text = '${result.stderr}\n${result.stdout}'.trim();
    if (text.isEmpty) return 'فشلت الطباعة عبر Windows spooler.';
    final firstLine = text
        .split('\n')
        .map((line) => line.trim())
        .firstWhere((line) => line.isNotEmpty, orElse: () => text);
    return 'فشلت الطباعة عبر Windows spooler: $firstLine';
  }

  /// `WritePrinter` with the RAW datatype is what sends ESC/POS bytes straight
  /// to the device instead of asking the driver to render a document.
  static String rawPrintScript(String queue, String filePath) {
    final safeQueue = queue.replaceAll("'", "''");
    final safePath = filePath.replaceAll("'", "''");
    return r'''
$ErrorActionPreference = 'Stop'
$source = @"
using System;
using System.Runtime.InteropServices;
public static class PosRawPrinter {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
  public struct DOCINFOW { public string pDocName; public string pOutputFile; public string pDatatype; }
  [DllImport("winspool.drv", CharSet = CharSet.Unicode, SetLastError = true)]
  public static extern bool OpenPrinter(string name, out IntPtr handle, IntPtr defaults);
  [DllImport("winspool.drv", SetLastError = true)]
  public static extern bool ClosePrinter(IntPtr handle);
  [DllImport("winspool.drv", CharSet = CharSet.Unicode, SetLastError = true)]
  public static extern int StartDocPrinter(IntPtr handle, int level, ref DOCINFOW info);
  [DllImport("winspool.drv", SetLastError = true)]
  public static extern bool EndDocPrinter(IntPtr handle);
  [DllImport("winspool.drv", SetLastError = true)]
  public static extern bool StartPagePrinter(IntPtr handle);
  [DllImport("winspool.drv", SetLastError = true)]
  public static extern bool EndPagePrinter(IntPtr handle);
  [DllImport("winspool.drv", SetLastError = true)]
  public static extern bool WritePrinter(IntPtr handle, byte[] data, int length, out int written);
  public static void Send(string printer, byte[] data) {
    IntPtr handle;
    if (!OpenPrinter(printer, out handle, IntPtr.Zero))
      throw new Exception("open printer failed " + Marshal.GetLastWin32Error());
    try {
      var info = new DOCINFOW();
      info.pDocName = "POS Receipt";
      info.pDatatype = "RAW";
      if (StartDocPrinter(handle, 1, ref info) == 0)
        throw new Exception("start document failed " + Marshal.GetLastWin32Error());
      try {
        if (!StartPagePrinter(handle)) throw new Exception("start page failed");
        int written;
        if (!WritePrinter(handle, data, data.Length, out written))
          throw new Exception("write failed " + Marshal.GetLastWin32Error());
        EndPagePrinter(handle);
      } finally { EndDocPrinter(handle); }
    } finally { ClosePrinter(handle); }
  }
}
"@
Add-Type -TypeDefinition $source -Language CSharp
$bytes = [System.IO.File]::ReadAllBytes('PATH_PLACEHOLDER')
[PosRawPrinter]::Send('QUEUE_PLACEHOLDER', $bytes)
'''
        .replaceAll('PATH_PLACEHOLDER', safePath)
        .replaceAll('QUEUE_PLACEHOLDER', safeQueue);
  }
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
