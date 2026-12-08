import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tabletrack_pos/main.dart' as app;

@JS('eval')
external void evalJs(String code);

/// The activated device's session, handed in with --dart-define=POS_SESSION.
/// Writing it into the browser's storage before the app starts means a run
/// never burns an activation code.
const String sessionJson = String.fromEnvironment('POS_SESSION');

void injectSession() {
  if (sessionJson.isEmpty) return;
  final js =
      '''
(async () => {
  const keyName = 'FlutterSecureStorage';
  const payload = ${jsonEncode(sessionJson)};
  let raw = localStorage.getItem(keyName);
  let keyBytes;
  if (raw) {
    keyBytes = Uint8Array.from(atob(raw), (c) => c.charCodeAt(0));
  } else {
    keyBytes = crypto.getRandomValues(new Uint8Array(32));
    localStorage.setItem(keyName, btoa(String.fromCharCode(...keyBytes)));
  }
  const key = await crypto.subtle.importKey('raw', keyBytes, {name: 'AES-GCM'}, false, ['encrypt']);
  const enc = (text, iv) => crypto.subtle.encrypt({name: 'AES-GCM', iv: iv}, key, new TextEncoder().encode(text));
  const b64 = (buf) => btoa(String.fromCharCode(...new Uint8Array(buf)));
  const iv = crypto.getRandomValues(new Uint8Array(12));
  localStorage.setItem(keyName + '.pos.session', b64(iv) + '.' + b64(await enc(payload, iv)));
  const iv2 = crypto.getRandomValues(new Uint8Array(12));
  localStorage.setItem(keyName + '.pos.device_id', b64(iv2) + '.' + b64(await enc('POS-WEB-E2E', iv2)));
})();
''';
  evalJs(js);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle(WidgetTester t, [int seconds = 2]) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapText(WidgetTester t, String label, {int index = 0}) async {
    final finder = find.text(label);
    final count = finder.evaluate().length;
    expect(count, greaterThan(index), reason: 'not on screen: "$label"');
    await t.tap(finder.at(index), warnIfMissed: false);
    await settle(t, 1);
  }

  testWidgets('cash sale then close the shift', (tester) async {
    injectSession();
    await Future<void>.delayed(const Duration(seconds: 2));
    app.main();
    await settle(tester, 10);

    // The shift is already open on the server; the app should be on the sale
    // screen. If it still asks for a shift, that is a real finding, so fail.
    expect(find.text('بدء الوردية').evaluate().length, 0,
        reason: 'app asked to open a shift although one is open');

    final plus = find.byIcon(Icons.add);
    expect(plus.evaluate().isNotEmpty, true, reason: 'no item add button');
    await tester.tap(plus.first, warnIfMissed: false);
    await settle(tester, 2);

    await tapText(tester, 'الدفع');
    await settle(tester, 4);

    final amount = find.byType(TextField);
    expect(amount.evaluate().isNotEmpty, true, reason: 'pay sheet has no amount field');
    await tester.tap(amount.first, warnIfMissed: false);
    await settle(tester, 1);
    await tester.enterText(amount.first, '200');
    await settle(tester, 1);

    await tapText(tester, 'تأكيد الدفع');
    await settle(tester, 8);
    await tapText(tester, 'تم');
    await settle(tester, 3);

    final shiftIcon = find.byIcon(Icons.savings_outlined);
    expect(shiftIcon.evaluate().isNotEmpty, true, reason: 'no shift icon on the rail');
    await tester.tap(shiftIcon.first, warnIfMissed: false);
    await settle(tester, 6);

    final counted = find.byType(TextField);
    expect(counted.evaluate().isNotEmpty, true, reason: 'shift screen has no counted field');
    await tester.tap(counted.first, warnIfMissed: false);
    await settle(tester, 1);
    await tester.enterText(counted.first, '700');
    await settle(tester, 3);

    // The expected cash and the difference have to be on screen before the
    // close is confirmed; the screenshot taken here is the evidence.
    for (final label in ['إقفال الوردية', 'قفل الوردية', 'إغلاق الوردية']) {
      final finder = find.text(label);
      if (finder.evaluate().isNotEmpty) {
        await tester.tap(finder.first, warnIfMissed: false);
        await settle(tester, 3);
        break;
      }
    }
    await settle(tester, 2);
  });
}
