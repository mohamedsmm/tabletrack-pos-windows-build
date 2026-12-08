import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../money.dart';

enum ReceiptAlign { right, center, left }

class ReceiptLine {
  const ReceiptLine(
    this.text, {
    this.bold = false,
    this.align = ReceiptAlign.right,
    this.doubleWidth = false,
    this.divider = false,
    this.gap = 0,
  });

  final String text;
  final bool bold;
  final ReceiptAlign align;
  final bool doubleWidth;
  final bool divider;
  final double gap;

  static const dividerLine = ReceiptLine('', divider: true);
}

/// A printable document, independent of the printer. The same object renders to
/// ESC/POS bytes for a thermal printer and to plain text for previews and tests.
class ReceiptDocument {
  const ReceiptDocument({
    required this.title,
    required this.lines,
    this.footer,
    this.width = 42,
  });

  final String title;
  final List<ReceiptLine> lines;
  final String? footer;
  final int width;

  String toPlainText() {
    final buffer = StringBuffer();
    for (final line in lines) {
      if (line.divider) {
        buffer.writeln('-' * width);
        continue;
      }
      buffer.writeln(line.text);
    }
    if (footer != null) buffer.writeln(footer);
    return buffer.toString();
  }

  Uint8List toEscPos() {
    final bytes = <int>[];
    void write(List<int> data) => bytes.addAll(data);
    void text(String value) => write(utf8.encode(value));

    write(const [0x1B, 0x40]); // init
    write(const [0x1B, 0x61, 0x01]); // center
    write(const [0x1B, 0x21, 0x30]); // double
    text(title);
    write(const [0x0A]);
    write(const [0x1B, 0x21, 0x00]);
    write(const [0x1B, 0x61, 0x00]); // right

    for (final line in lines) {
      if (line.divider) {
        text('-' * width);
        write(const [0x0A]);
        continue;
      }
      if (line.gap > 0) write(List.filled(line.gap.round(), 0x0A));
      write(const [0x1B, 0x61, 0x00]);
      if (line.bold) write(const [0x1B, 0x45, 0x01]);
      write(const [0x1B, 0x21, 0x00]);
      text(line.text);
      write(const [0x0A]);
      if (line.bold) write(const [0x1B, 0x45, 0x00]);
    }

    if (footer != null) {
      write(const [0x1B, 0x61, 0x01]);
      text(footer!);
      write(const [0x0A]);
    }
    write(const [0x1B, 0x64, 0x04]); // feed
    write(const [0x1D, 0x56, 0x42, 0x00]); // cut
    return Uint8List.fromList(bytes);
  }

  /// 42 columns of a real receipt, as the design's "المطبوعات" preview shows it.
  static String padRow(String right, String left, {int width = 42}) {
    final gap = width - right.length - left.length;
    if (gap <= 0) return '$right $left';
    return '$right${' ' * gap}$left';
  }

  static String money(Money value) => value.format(grouping: false);
}

class PrinterTarget {
  const PrinterTarget({
    required this.name,
    this.host,
    this.port = 9100,
    this.filePath,
  });

  final String name;
  final String? host;
  final int port;
  final String? filePath;

  bool get isNetwork => host != null && host!.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'name': name,
        'host': host,
        'port': port,
        'filePath': filePath,
      };

  factory PrinterTarget.fromJson(Map<String, dynamic> json) => PrinterTarget(
        name: json['name']?.toString() ?? 'طابعة',
        host: json['host']?.toString(),
        port: (json['port'] as num?)?.toInt() ?? 9100,
        filePath: json['filePath']?.toString(),
      );
}

/// Sends bytes to a network printer on port 9100, or writes them to a file so a
/// receipt can be inspected without hardware.
class PrinterService {
  const PrinterService();

  Future<void> print(PrinterTarget target, ReceiptDocument document) async {
    final bytes = document.toEscPos();
    if (target.isNetwork) {
      final socket = await Socket.connect(
        target.host!,
        target.port,
        timeout: const Duration(seconds: 6),
      );
      try {
        socket.add(bytes);
        await socket.flush();
      } finally {
        await socket.close();
      }
      return;
    }
    final path = target.filePath;
    if (path != null && path.isNotEmpty) {
      final file = File(path);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
      return;
    }
    throw StateError('الطابعة ليس لها عنوان شبكة.');
  }
}
