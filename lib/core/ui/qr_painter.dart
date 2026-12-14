import 'package:flutter/material.dart';
import 'package:qr/qr.dart';

class QrPainter extends CustomPainter {
  QrPainter(this.data);

  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final image = QrImage(QrCode(payload: QrPayload.fromString(data)));
    final cell = size.width / image.moduleCount;
    final paint = Paint()..color = const Color(0xFF000000);
    for (var row = 0; row < image.moduleCount; row++) {
      for (var column = 0; column < image.moduleCount; column++) {
        if (image.isDark(row, column)) {
          canvas.drawRect(Rect.fromLTWH(column * cell, row * cell, cell + .5, cell + .5), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(QrPainter old) => old.data != data;
}

// SUMMARY
// Draws a QR code for any text in black squares, used on the printed receipt and on the till's pairing screen.
