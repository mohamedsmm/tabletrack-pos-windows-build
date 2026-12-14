import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'bidi.dart';
import 'raster.dart';
import 'receipt.dart';

/// Draws a [ReceiptDocument] into the printer's own dot grid.
///
/// The receipt is laid out by Flutter's text engine, so Arabic comes out shaped
/// and joined exactly as the design shows it, and the printer only has to burn
/// dots: no code page, no firmware Arabic support, no font on the device.
class ReceiptRasterizer {
  const ReceiptRasterizer({
    this.fontFamily = 'Satoshi',
    this.fontFamilyFallback = const ['Noto Sans Arabic'],
    this.threshold = 175,
  });

  final String fontFamily;

  /// Arabic comes from the second family: the first has no Arabic glyphs.
  final List<String> fontFamilyFallback;
  final int threshold;

  /// Space around the content, in dots.
  int get margin => 10;

  Future<DotBitmap> render(ReceiptDocument document) async {
    final widthDots = document.paper.dotWidth;
    if (document.drawing case final draw?) return _toBitmap(await draw(widthDots));
    final contentWidth = widthDots - margin * 2;

    final fontSize = _fitFontSize(document, contentWidth);
    final painters = _layOut(document, contentWidth, fontSize);
    var height = margin.toDouble();
    for (final entry in painters) {
      height += entry.height;
    }
    height += margin;
    final heightDots = height.ceil().clamp(1, 6000);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, widthDots.toDouble(), heightDots.toDouble()),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, widthDots.toDouble(), heightDots.toDouble()),
      Paint()..color = const Color(0xFFFFFFFF),
    );

    var y = margin.toDouble();
    for (final entry in painters) {
      if (entry.divider) {
        canvas.drawRect(
          Rect.fromLTWH(
            margin.toDouble(),
            y + entry.height / 2,
            contentWidth.toDouble(),
            2,
          ),
          Paint()..color = const Color(0xFF000000),
        );
      } else if (entry.isRow) {
        final columns = entry.columns;
        final rowTop = y + entry.topPadding;
        final contentWidth = entry.width;
        // Right column hugs the right edge, left column the left edge, and a
        // middle column (the quantity) sits centred between them.
        if (columns.length == 2) {
          columns[1].paint(canvas, Offset(margin.toDouble(), rowTop));
          columns[0].paint(
            canvas,
            Offset(margin + contentWidth - columns[0].width, rowTop),
          );
        } else {
          columns[columns.length - 1].paint(
            canvas,
            Offset(margin.toDouble(), rowTop),
          );
          columns[0].paint(
            canvas,
            Offset(margin + contentWidth - columns[0].width, rowTop),
          );
          final middle = columns[1];
          middle.paint(
            canvas,
            Offset(margin + (contentWidth - middle.width) / 2, rowTop),
          );
        }
      } else {
        entry.painter!.paint(
          canvas,
          Offset(margin.toDouble(), y + entry.topPadding),
        );
      }
      y += entry.height;
    }

    final picture = recorder.endRecording();
    return _toBitmap(await picture.toImage(widthDots, heightDots));
  }

  Future<DotBitmap> _toBitmap(ui.Image image) async {
    final widthDots = image.width;
    final heightDots = image.height;
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    if (data == null) {
      throw StateError('تعذّر تجهيز صورة الإيصال للطباعة.');
    }
    return bitmapFromRgba(
      data.buffer.asUint8List(),
      widthDots,
      heightDots,
      threshold: threshold,
    );
  }

  /// The biggest type size at which the widest line still fits the paper, so a
  /// long item name shrinks the receipt instead of running off the edge.
  double _fitFontSize(ReceiptDocument document, int contentWidth) {
    final samples = <String>[
      document.title,
      for (final line in document.lines)
        if (!line.divider && line.text.trim().isNotEmpty) line.text,
      if (document.footer != null) document.footer!,
    ];
    var low = 14.0;
    var high = 40.0;
    for (var i = 0; i < 8; i++) {
      final mid = (low + high) / 2;
      final widest = samples
          .map((text) => _measure(text, mid, FontWeight.w400).width)
          .fold<double>(0, (a, b) => a > b ? a : b);
      if (widest <= contentWidth) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return low;
  }

  TextPainter _measure(String text, double fontSize, FontWeight weight) =>
      TextPainter(
        text: TextSpan(
          text: isolateLtrRuns(text),
          style: TextStyle(
            fontFamily: fontFamily,
            fontFamilyFallback: fontFamilyFallback,
            fontSize: fontSize,
            fontWeight: weight,
            color: const Color(0xFF000000),
            height: 1.25,
          ),
        ),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,
      )..layout(maxWidth: double.infinity);

  /// A padded row is a table row, not one long string: it is drawn as separate
  /// columns so a proportional font can never wrap the header or shift an
  /// amount off its column at 48 characters.
  static List<String> splitColumns(String text) {
    final parts = <String>[];
    final matches = RegExp(r' {2,}').allMatches(text).toList();
    if (matches.isEmpty) return <String>[text];
    var start = 0;
    for (final match in matches) {
      parts.add(text.substring(start, match.start));
      start = match.end;
    }
    parts.add(text.substring(start));
    return parts.where((part) => part.trim().isNotEmpty).toList();
  }

  List<_LineBox> _layOut(
    ReceiptDocument document,
    int contentWidth,
    double fontSize,
  ) {
    final boxes = <_LineBox>[];
    void add(
      String text, {
      bool bold = false,
      ReceiptAlign align = ReceiptAlign.right,
      double scale = 1,
      int gap = 0,
    }) {
      if (text.isEmpty) {
        boxes.add(_LineBox.text(_emptyLine(fontSize), topPadding: 0));
        return;
      }
      final columns = splitColumns(text);
      if (columns.length > 1) {
        final painters = <TextPainter>[];
        for (final column in columns) {
          final painter = TextPainter(
            text: TextSpan(
              text: isolateLtrRuns(column.trim()),
              style: TextStyle(
                fontFamily: fontFamily,
            fontFamilyFallback: fontFamilyFallback,
                fontSize: fontSize * scale,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                color: const Color(0xFF000000),
                height: 1.25,
              ),
            ),
            textDirection: TextDirection.rtl,
          )..layout();
          painters.add(painter);
        }
        boxes.add(
          _LineBox.row(painters, contentWidth.toDouble(), topPadding: gap * 4),
        );
        return;
      }
      final painter = TextPainter(
        text: TextSpan(
          text: isolateLtrRuns(text),
          style: TextStyle(
            fontFamily: fontFamily,
            fontFamilyFallback: fontFamilyFallback,
            fontSize: fontSize * scale,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            color: const Color(0xFF000000),
            height: 1.25,
          ),
        ),
        textDirection: TextDirection.rtl,
        textAlign: switch (align) {
          ReceiptAlign.right => TextAlign.right,
          ReceiptAlign.center => TextAlign.center,
          ReceiptAlign.left => TextAlign.left,
        },
      )..layout(maxWidth: contentWidth.toDouble());
      boxes.add(_LineBox.text(painter, topPadding: gap * 4));
    }

    add(document.title, bold: true, align: ReceiptAlign.center, scale: 1.35);
    for (final line in document.lines) {
      if (line.divider) {
        boxes.add(_LineBox.divider(fontSize * 0.9));
        continue;
      }
      add(
        line.text,
        bold: line.bold,
        align: line.align,
        scale: line.doubleWidth ? 1.35 : 1,
        gap: line.gap.round(),
      );
    }
    if (document.footer != null) {
      add(document.footer!, align: ReceiptAlign.center);
    }
    return boxes;
  }

  TextPainter _emptyLine(double fontSize) => TextPainter(
    text: TextSpan(
      text: ' ',
      style: TextStyle(
        fontFamily: fontFamily,
            fontFamilyFallback: fontFamilyFallback,
        fontSize: fontSize * 0.6,
        height: 1,
      ),
    ),
    textDirection: TextDirection.rtl,
  )..layout();
}

class _LineBox {
  _LineBox.text(TextPainter this.painter, {required this.topPadding})
    : divider = false,
      columns = const <TextPainter>[],
      width = 0,
      height = painter.height + topPadding;

  _LineBox.row(this.columns, this.width, {required this.topPadding})
    : painter = null,
      divider = false,
      height =
          columns
              .map((painter) => painter.height)
              .reduce((a, b) => a > b ? a : b) +
          topPadding;

  _LineBox.divider(this.height)
    : painter = null,
      divider = true,
      columns = const <TextPainter>[],
      width = 0,
      topPadding = 0;

  final TextPainter? painter;
  final List<TextPainter> columns;
  final double width;
  final bool divider;
  final double height;
  final double topPadding;

  bool get isRow => columns.isNotEmpty;
}
