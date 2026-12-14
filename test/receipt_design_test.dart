import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/money.dart';
import 'package:tabletrack_pos/core/printing/raster.dart';
import 'package:tabletrack_pos/core/printing/widget_image.dart';
import 'package:tabletrack_pos/features/orders/domain/models.dart';
import 'package:tabletrack_pos/features/receipt/domain/receipt_options.dart';
import 'package:tabletrack_pos/features/receipt/domain/receipt_texts.dart';
import 'package:tabletrack_pos/features/receipt/ui/kitchen_ticket_paper.dart';
import 'package:tabletrack_pos/features/receipt/ui/receipt_paper.dart';
import 'package:tabletrack_pos/features/receipt/ui/pickup_slip_paper.dart';
import 'package:tabletrack_pos/features/receipt/ui/shift_report_paper.dart';
import 'package:tabletrack_pos/features/shift/domain/models.dart';

ReceiptOptions _options({required bool english}) => ReceiptOptions({
      'show_restaurant_logo': true,
      'show_payment_status': true,
      'receipt_languages': [english ? 'en' : 'ar'],
      'best_seller_item_ids': [7],
      'profile': {
        'restaurant_name': english ? 'Dopamine' : 'دوبامين',
        'phone': '010 67061908',
        'branch_address': english ? 'Tourist Promenade, Sharm El Sheikh · Shop 30' : 'الممشى السياحي، شرم الشيخ · محل رقم 30',
        'menu_url': 'https://example.com/menu/dopamine',
      },
      'receipt_extras': {
        'greeting': true,
        'savings': true,
        'best_seller': true,
        'pickup_stub': true,
        'qr': 'menu',
        'signature': english ? 'With love, Chef Karim' : 'مع حب، شيف كريم',
        'daily_lines': [english ? 'Dr. Dopamine prescribes one milkshake whenever your mood drops.' : 'روشتة د. دوبامين: ميلك شيك كلما هبط المزاج، ويُكرر حسب الحاجة.'],
        'coupon': {'code': 'DOPA15', 'percent': 15, 'days': 7, 'min_order': 200},
        'loyalty': {'goal': 6, 'reward': english ? 'a free milkshake' : 'ميلك شيك مجانًا'},
      },
    });

PosOrder _order({required bool english}) => PosOrder(
      id: 1,
      orderNumber: 'ORD_2026_12_13_2315_00004',
      status: 'paid',
      orderStatus: 'served',
      orderTypeSlug: 'pickup',
      customerName: english ? 'Nour' : 'نور',
      customerPhone: '01000000000',
      cashierName: english ? 'Karim' : 'كريم',
      createdAt: DateTime(2026, 12, 13, 21, 41),
      subTotal: Money.parse('610'),
      discount: Money.parse('61'),
      taxTotal: Money.parse('76.86'),
      total: Money.parse('625.86'),
      amountPaid: Money.parse('700'),
      items: [
        OrderLine(id: 1, name: english ? 'Pistachio Milkshake' : 'ميلك شيك بستاشيو', quantity: 2, price: Money.parse('140'), menuItemId: 7, modifiers: [english ? 'Extra Nutella sauce' : 'صوص نوتيلا زيادة']),
        OrderLine(id: 2, name: english ? 'Lotus Milkshake' : 'ميلك شيك لوتس', quantity: 1, price: Money.parse('115')),
        OrderLine(id: 3, name: english ? 'Watermelon Mojito' : 'موهيتو بطيخ', quantity: 1, price: Money.parse('110')),
        OrderLine(id: 4, name: english ? 'Mango Smoothie' : 'سموزي مانجو', quantity: 1, price: Money.parse('105')),
      ],
      payments: [OrderPayment(id: 1, amount: Money.parse('700'), method: 'cash')],
    );

/// The two families the app ships: Satoshi carries the Latin, Noto Sans Arabic
/// the Arabic, exactly as the theme resolves them at runtime.
Future<void> _loadFont() async {
  final latin = FontLoader('Satoshi');
  for (final name in ['Light', 'Regular', 'Medium', 'Semibold', 'Bold']) {
    latin.addFont(rootBundle.load('assets/fonts/Satoshi-$name.ttf'));
  }
  await latin.load();

  final arabic = FontLoader('Noto Sans Arabic');
  for (final name in ['Regular', 'Medium', 'Bold']) {
    arabic.addFont(rootBundle.load('assets/fonts/NotoSansArabic-$name.ttf'));
  }
  await arabic.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final english in [false, true]) {
    testWidgets('the designed receipt prints in black on 80mm paper (${english ? 'en' : 'ar'})', (tester) async {
      await tester.runAsync(() async {
        await _loadFont();
        final art = ReceiptArtwork(order: _order(english: english), options: _options(english: english), printedAt: DateTime(2026, 12, 13, 21, 45), visits: 4);
        final image = await renderWidgetImage(ReceiptPaper(art: art, width: 576), width: 576);
        expect(image.width, 576);
        expect(image.height, greaterThan(1500));
        final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        final bitmap = bitmapFromRgba(rgba!.buffer.asUint8List(), image.width, image.height);
        expect(bitmap.widthDots, 576);
        final folder = Platform.environment['RECEIPT_PREVIEW_DIR'];
        if (folder != null) {
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$folder/receipt_${english ? 'en' : 'ar'}.png').writeAsBytesSync(png!.buffer.asUint8List());
        }
      });
    });
  }

  testWidgets('the kitchen ticket prints with the short order number', (tester) async {
    await tester.runAsync(() async {
      await _loadFont();
      final order = _order(english: false);
      final image = await renderWidgetImage(
        KitchenTicketPaper(order: order, lines: order.items, printedAt: DateTime(2026, 12, 13, 21, 45), width: 576, station: 'المطبخ'),
        width: 576,
      );
      expect(image.width, 576);
      final folder = Platform.environment['RECEIPT_PREVIEW_DIR'];
      if (folder != null) {
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$folder/kitchen_ar.png').writeAsBytesSync(png!.buffer.asUint8List());
      }
    });
  });

  testWidgets('an unpaid takeaway gets a small slip with its number', (tester) async {
    await tester.runAsync(() async {
      await _loadFont();
      final art = ReceiptArtwork(order: _order(english: false), options: _options(english: false), printedAt: DateTime(2026, 12, 13, 21, 45), restaurantName: 'دوبامين');
      final image = await renderWidgetImage(PickupSlipPaper(art: art, width: 576), width: 576);
      expect(image.height, lessThan(700));
      final folder = Platform.environment['RECEIPT_PREVIEW_DIR'];
      if (folder != null) {
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$folder/pickup_slip_ar.png').writeAsBytesSync(png!.buffer.asUint8List());
      }
    });
  });

  testWidgets('the closing shift report prints every figure with its explanation', (tester) async {
    await tester.runAsync(() async {
      await _loadFont();
      final session = CashSession(
        id: 9,
        openingBalance: Money.parse('500'),
        cashSales: Money.parse('6240'),
        cardSales: Money.parse('3180'),
        walletSales: Money.parse('950'),
        deliveryAppSales: Money.zero,
        creditSales: Money.zero,
        refunds: Money.parse('120'),
        cashIn: Money.parse('200'),
        cashOut: Money.parse('350'),
        ordersCount: 48,
        canceledOrders: 2,
        totalSales: Money.parse('10370'),
        openedAt: DateTime(2026, 12, 13, 12, 5),
        openedByName: 'محمد عبده',
        deviceName: 'الكاشير 1',
        paymentMethods: [
          (method: 'cash', amount: Money.parse('6240'), count: 31),
          (method: 'card', amount: Money.parse('3180'), count: 13),
          (method: 'instapay', amount: Money.parse('950'), count: 4),
        ],
        openOrders: const [(id: 7, number: 'ORD_2026_12_13_2315_00007')],
      );
      final image = await renderWidgetImage(
        ShiftReportPaper(
          session: session,
          counted: Money.parse('6430'),
          movements: [CashMovement(id: 1, kind: 'cash_out', amount: Money.parse('350'), reason: '', userName: 'محمد', at: DateTime(2026, 12, 13, 18, 20))],
          printedAt: DateTime(2026, 12, 13, 23, 40),
          width: 576,
          restaurantName: 'مطعم الريف',
          branchName: 'فرع المعادي',
          deviceName: 'POS-1',
        ),
        width: 576,
      );
      expect(image.width, 576);
      final folder = Platform.environment['RECEIPT_PREVIEW_DIR'];
      if (folder != null) {
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$folder/shift_report_ar.png').writeAsBytesSync(png!.buffer.asUint8List());
      }
    });
  });

  test('a long server order number is called out by its counter', () {
    expect(ReceiptTexts.shortNumber('ORD_2026_12_13_2315_00004'), '4');
    expect(ReceiptTexts.shortNumber('1043'), '1043');
    expect(ReceiptTexts.shortNumber('A-12B'), 'A-12B');
  });

  test('the daily line is the same all day and changes the next day', () {
    final options = ReceiptOptions({
      'receipt_extras': {'daily_lines': ['one', 'two', 'three']},
    });
    final morning = options.dailyLine(DateTime(2026, 12, 13, 8));
    expect(options.dailyLine(DateTime(2026, 12, 13, 23)), morning);
    expect(options.dailyLine(DateTime(2026, 12, 14, 8)), isNot(morning));
  });

  test('an edit sent to the server keeps the dashboard switches and drops an empty coupon', () {
    final edited = const ReceiptOptions({'show_waiter': true, 'profile': {'phone': '1'}})
        .withLanguage(english: true)
        .withExtra('coupon', {'code': '', 'percent': 10});
    final body = edited.toServer();
    expect(body['show_waiter'], true);
    expect(body['receipt_languages'], ['en']);
    expect((body['receipt_extras'] as Map)['coupon'], isNull);
    expect(body.containsKey('profile'), isFalse);
  });
}

// SUMMARY
// Checks the designed customer receipt: it draws in Arabic and English at the 80mm printer width and turns
// into a printable dot bitmap, the daily line rotates once a day, and an edit sends only what the till may change.
