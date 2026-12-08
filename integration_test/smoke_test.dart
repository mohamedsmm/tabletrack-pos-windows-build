import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tabletrack_pos/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app boots and shows something', (tester) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 2));
    final texts = find.byType(RichText);
    // ignore: avoid_print
    print('WIDGETS: ${tester.widgetList(texts).length}');
    for (final label in ['اختر حسابك', 'صباح الخير', 'كاشير تجريبي', 'دخول']) {
      // ignore: avoid_print
      print('FOUND $label: ${find.text(label).evaluate().length}');
    }
  });
}
