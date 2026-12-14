import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/api/api_client.dart';
import 'package:tabletrack_pos/core/api/api_exception.dart';
import 'package:tabletrack_pos/core/session/session.dart';
import 'package:tabletrack_pos/core/theme/tokens.dart';
import 'package:tabletrack_pos/core/ui/widgets.dart';

void main() {
  tearDown(() {
    Palette.useAccent(Palette.brand);
    Motion.calm = false;
  });

  test('appearance choices survive a restart', () {
    final saved = Session(accentColor: 0xFF2563EB, calmMotion: true, largeText: true, offlineTestMode: true);
    final restored = Session.fromJson(saved.toJson());
    expect(restored.accentColor, 0xFF2563EB);
    expect(restored.calmMotion, isTrue);
    expect(restored.largeText, isTrue);
    expect(restored.offlineTestMode, isTrue);
    final old = Session.fromJson(const {});
    expect(old.accentColor, isNull);
    expect(old.calmMotion, isFalse);
  });

  test('a light brand colour gets dark text on it', () {
    Palette.useAccent(const Color(0xFFCA8A04));
    expect(Palette.onAccent, isNot(Colors.white));
    Palette.useAccent(const Color(0xFF7C3AED));
    expect(Palette.onAccent, Colors.white);
    expect(Palette.brandChoices.first, Palette.brand);
  });

  test('working without internet never reaches the server', () async {
    final api = ApiClient(baseUrl: 'http://127.0.0.1:9')..workOffline = true;
    await expectLater(
      api.get('/pos/orders'),
      throwsA(isA<ApiException>().having((e) => e.failure, 'failure', ApiFailure.offline)),
    );
    await expectLater(
      api.post('/pos/orders', body: const {}),
      throwsA(isA<ApiException>().having((e) => e.failure, 'failure', ApiFailure.offline)),
    );
  });

  test('calm motion turns animations off', () {
    expect(Motion.of(200), const Duration(milliseconds: 200));
    Motion.calm = true;
    expect(Motion.of(200), Duration.zero);
  });

  testWidgets('buttons still tap with the new press animation', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [Palette.light]),
      home: Scaffold(body: Center(child: PrimaryButton(label: 'حفظ', onTap: () => taps++))),
    ));
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(taps, 1);
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [Palette.light]),
      home: const Scaffold(body: PopIn(child: Text('نافذة'))),
    ));
    await tester.pumpAndSettle();
    expect(find.text('نافذة'), findsOneWidget);
  });
}

// SUMMARY
// Tests for the till's own settings: saved appearance choices, readable text on any brand colour,
// the "work without internet" switch keeping calls off the network, calm motion, and button taps.
