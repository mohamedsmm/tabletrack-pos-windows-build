import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tabletrack_pos/main.dart' as app;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> settle(WidgetTester t, [int seconds = 2]) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<bool> tapText(WidgetTester t, String label, {int index = 0}) async {
    final finder = find.text(label);
    final count = finder.evaluate().length;
    // ignore: avoid_print
    print('TAP "$label" candidates=$count index=$index');
    if (count <= index) return false;
    await t.tap(finder.at(index), warnIfMissed: false);
    await settle(t, 1);
    return true;
  }

  testWidgets('pay one item cash', (tester) async {
    app.main();
    await settle(tester, 8);

    // 1. login
    if (find.text('كاشير تجريبي').evaluate().isNotEmpty) {
      await tapText(tester, 'كاشير تجريبي');
      for (final digit in ['1', '2', '3', '4']) {
        await tapText(tester, digit);
      }
      await tapText(tester, 'دخول');
      await settle(tester, 6);
    }
    await binding.takeScreenshot('01-after-login');

    // 2. a shift may be required before selling
    if (find.text('بدء الوردية').evaluate().isNotEmpty) {
      // ignore: avoid_print
      print('SHIFT: opening a shift with the starting balance left as is');
      await tapText(tester, 'بدء الوردية');
      await settle(tester, 6);
      await binding.takeScreenshot('02-shift-open');
    }

    // 3. one item into the cart
    final plus = find.byIcon(Icons.add);
    // ignore: avoid_print
    print('PLUS BUTTONS: ${plus.evaluate().length}');
    if (plus.evaluate().isNotEmpty) {
      await tester.tap(plus.first, warnIfMissed: false);
      await settle(tester, 2);
    }
    await binding.takeScreenshot('03-cart');

    // 4. the pay sheet
    final pay = find.text('الدفع');
    // ignore: avoid_print
    print('PAY LABELS: ${pay.evaluate().length}');
    await tester.tap(pay.first, warnIfMissed: false);
    await settle(tester, 2);
    await binding.takeScreenshot('04-pay-sheet');
    // ignore: avoid_print
    print('SHEET OPEN: تأكيد الدفع=${find.text('تأكيد الدفع').evaluate().length}');

    // 5. 200 cash
    final fields = find.byType(TextField);
    // ignore: avoid_print
    print('TEXT FIELDS: ${fields.evaluate().length}');
    if (fields.evaluate().isNotEmpty) {
      await tester.tap(fields.first, warnIfMissed: false);
      await settle(tester, 1);
      await tester.enterText(fields.first, '200');
      await settle(tester, 1);
    }
    await binding.takeScreenshot('05-amount');
    await tapText(tester, 'تأكيد الدفع');
    await settle(tester, 6);
    await binding.takeScreenshot('06-after-confirm');

    for (final label in ['تم التحصيل', 'الباقي', 'رقم العملية', 'السيرفر رفض العملية.']) {
      // ignore: avoid_print
      print('AFTER $label: ${find.textContaining(label).evaluate().length}');
    }
  });
}
