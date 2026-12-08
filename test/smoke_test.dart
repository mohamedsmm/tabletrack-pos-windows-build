import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('can render text to an image offscreen', () async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final painter = TextPainter(
      text: const TextSpan(text: 'فاتورة رقم 151', style: TextStyle(fontSize: 24, color: Colors.black)),
      textDirection: TextDirection.rtl,
    )..layout(maxWidth: 384);
    painter.paint(canvas, Offset.zero);
    final picture = recorder.endRecording();
    final image = await picture.toImage(384, 60);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    var dark = 0;
    for (var i = 0; i < data!.lengthInBytes; i += 4) {
      if (data.getUint8(i) < 128) dark++;
    }
    // ignore: avoid_print
    print('dark pixels: $dark of ${384 * 60}');
    expect(dark, greaterThan(50));
  });
}
