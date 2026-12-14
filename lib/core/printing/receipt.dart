import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../money.dart';
import 'escpos.dart';

enum ReceiptAlign { right, center, left }

/// Paper widths a thermal printer can be loaded with. The column count is what
/// the layout uses; a 58mm head fits 32 characters, an 80mm head 48.
enum PaperWidth {
  mm58(32, 384),
  mm80(48, 576);

  const PaperWidth(this.columns, this.dotWidth);

  /// Characters per line in text mode.
  final int columns;

  /// Printable dots across the head, the width a raster receipt is drawn at.
  final int dotWidth;
}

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
    this.paper = PaperWidth.mm80,
    this.codePage = EscPosCodePage.cp1256,
    this.drawing,
  });

  /// Columns for the loaded paper.
  int get width => paper.columns;

  final String title;
  final List<ReceiptLine> lines;
  final String? footer;
  final PaperWidth paper;
  final EscPosCodePage codePage;

  /// The designed paper at the given width in dots; text mode still prints [lines].
  final Future<ui.Image> Function(int widthDots)? drawing;

  ReceiptDocument withDrawing(Future<ui.Image> Function(int widthDots) draw) => ReceiptDocument(
        title: title,
        lines: lines,
        footer: footer,
        paper: paper,
        codePage: codePage,
        drawing: draw,
      );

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
    void text(String value) => write(encodeEscPosText(value, codePage));

    write(const [0x1B, 0x40]); // init
    write([0x1B, 0x74, codePage.escposIndex]); // code page for Arabic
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
      write([
        0x1B,
        0x61,
        switch (line.align) {
          ReceiptAlign.right => 0x02,
          ReceiptAlign.center => 0x01,
          ReceiptAlign.left => 0x00,
        },
      ]);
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

  /// One receipt row: label on the right, amount on the left, padded to the
  /// paper width so columns line up on the printer.
  static String padRow(String label, String amount, {int width = 48}) {
    final gap = width - displayWidth(label) - displayWidth(amount);
    if (gap <= 0) return '$label $amount';
    return '$label${' ' * gap}$amount';
  }

  static String money(Money value) => value.format(grouping: false);

  /// Three columns on one row: label on the right, quantity centred, amount on
  /// the left, the way the printed table is designed. Text mode gets a padded
  /// string; the raster path splits it on the wide gaps and draws real columns.
  static String padColumns(List<String> columns, {int width = 48}) {
    if (columns.length != 3) return columns.join('   ');
    final right = columns[0];
    final center = columns[1];
    final left = columns[2];
    final free = width - right.length - center.length - left.length;
    final firstGap = (free ~/ 2).clamp(2, 999);
    final secondGap = (free - firstGap).clamp(2, 999);
    return '$right${' ' * firstGap}$center${' ' * secondGap}$left';
  }
}

/// How the printer is wired to this machine.
enum PrinterConnection {
  network('شبكة'),
  usb('USB'),
  file('ملف');

  const PrinterConnection(this.label);
  final String label;
}

/// Where the bytes go. A network printer takes them on a TCP socket, a USB
/// printer takes them through the Windows spooler queue it is installed on.
class PrinterTarget {
  const PrinterTarget({
    required this.name,
    this.connection = PrinterConnection.network,
    this.host,
    this.port = 9100,
    this.queueName,
    this.filePath,
  });

  final String name;
  final PrinterConnection connection;
  final String? host;
  final int port;
  final String? queueName;
  final String? filePath;

  bool get isNetwork => connection == PrinterConnection.network;
  bool get isUsb => connection == PrinterConnection.usb;

  String get address => switch (connection) {
    PrinterConnection.network => '${host ?? ''}:$port',
    PrinterConnection.usb => queueName ?? '',
    PrinterConnection.file => filePath ?? '',
  };

  Map<String, dynamic> toJson() => {
    'name': name,
    'connection': connection.name,
    'host': host,
    'port': port,
    'queueName': queueName,
    'filePath': filePath,
  };

  factory PrinterTarget.fromJson(Map<String, dynamic> json) => PrinterTarget(
    name: json['name']?.toString() ?? 'طابعة',
    connection: PrinterConnection.values.firstWhere(
      (value) => value.name == json['connection'],
      orElse: () => PrinterConnection.network,
    ),
    host: json['host']?.toString(),
    port: (json['port'] as num?)?.toInt() ?? 9100,
    queueName: json['queueName']?.toString(),
    filePath: json['filePath']?.toString(),
  );
}
