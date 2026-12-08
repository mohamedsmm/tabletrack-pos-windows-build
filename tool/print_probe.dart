import 'dart:async';
import 'dart:io';

import 'package:tabletrack_pos/core/money.dart';
import 'package:tabletrack_pos/core/printing/receipt.dart';

Future<void> main() async {
  final received = <int>[];
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 9100);
  final done = Completer<void>();
  server.listen((socket) {
    socket.listen((data) {
      received.addAll(data);
    }, onDone: () {
      if (!done.isCompleted) done.complete();
    });
  });

  final document = ReceiptDocument(
    title: 'كاشير المطاعم',
    lines: [
      ReceiptLine(ReceiptDocument.padRow('فاتورة رقم 151', '12:48')),
      ReceiptLine('طاولة 4 · صالة', align: ReceiptAlign.right),
      ReceiptLine.dividerLine,
      ReceiptLine(ReceiptDocument.padRow('2× مشكل مشويات', '320.00')),
      ReceiptLine(ReceiptDocument.padRow('1× ريش ضاني', '390.00')),
      ReceiptLine.dividerLine,
      ReceiptLine(ReceiptDocument.padRow('الإجمالي', '710.00'), bold: true),
    ],
    footer: 'شكرًا لزيارتكم',
  );

  const service = PrinterService();
  try {
    await service.print(
      const PrinterTarget(name: 'test', host: '127.0.0.1', port: 9100),
      document,
    );
    print('print() completed without error');
  } catch (error) {
    print('print() threw: $error');
  }
  await done.future.timeout(const Duration(seconds: 3), onTimeout: () {});
  await server.close();

  final bytes = received;
  print('bytes received: ${bytes.length}');
  final utf8Text = String.fromCharCodes(bytes);
  print('--- raw as chars (first 240) ---');
  print(utf8Text.substring(0, bytes.length < 240 ? bytes.length : 240));
  print('--- utf8 decode ---');
  try {
    print(const Utf8Decoder(allowMalformed: true).convert(bytes));
  } catch (error) {
    print('decode failed: $error');
  }
  print('--- contains ESC t (code page select 1B 74)? '
      '${_hasSeq(bytes, [0x1B, 0x74])}');
  print('--- contains ESC a 2 (center)? ${_hasSeq(bytes, [0x1B, 0x61, 0x02])}');
  print('--- first 40 bytes hex: '
      '${bytes.take(40).map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ')}');

  // failure path: nothing listening on 9101
  try {
    await service.print(
      const PrinterTarget(name: 'dead', host: '127.0.0.1', port: 9101),
      document,
    );
    print('dead printer: no error thrown');
  } catch (error) {
    print('dead printer threw: ${error.runtimeType} $error');
  }
}

bool _hasSeq(List<int> bytes, List<int> seq) {
  for (var i = 0; i + seq.length <= bytes.length; i++) {
    var hit = true;
    for (var j = 0; j < seq.length; j++) {
      if (bytes[i + j] != seq[j]) {
        hit = false;
        break;
      }
    }
    if (hit) return true;
  }
  return false;
}
