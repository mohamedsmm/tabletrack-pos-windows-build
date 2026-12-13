import '../../orders/domain/models.dart';

class ReceiptTexts {
  const ReceiptTexts({required this.english});

  final bool english;

  String _pick(String arabic, String latin) => english ? latin : arabic;

  String get orderNo => _pick('رقم الطلب', 'Order No.');
  String get date => _pick('التاريخ', 'Date');
  String get time => _pick('الوقت', 'Time');
  String get table => _pick('الطاولة', 'Table');
  String get guests => _pick('الضيوف', 'Guests');
  String get cashier => _pick('الكاشير', 'Cashier');
  String get quantity => _pick('ك', 'Qty');
  String get item => _pick('الصنف', 'Item');
  String get amount => _pick('المبلغ', 'Amount');
  String get each => _pick('للواحدة', 'each');
  String get bestSeller => _pick('الأكثر طلبًا', 'Best seller');
  String get subtotal => _pick('المجموع', 'Subtotal');
  String get discount => _pick('الخصم', 'Discount');
  String get service => _pick('الخدمة', 'Service');
  String get tax => _pick('الضريبة', 'Tax');
  String get delivery => _pick('التوصيل', 'Delivery');
  String get total => _pick('الإجمالي', 'Total');
  String get currency => _pick('ج.م', 'EGP');
  String get paid => _pick('مدفوع', 'PAID');
  String get unpaid => _pick('غير مدفوع', 'UNPAID');
  String get change => _pick('الباقي للعميل', 'Change');
  String get due => _pick('المستحق', 'Amount due');
  String get deliverTo => _pick('التوصيل إلى', 'Deliver to');
  String get customer => _pick('العميل', 'Customer');
  String get thanks => _pick('شكرًا لزيارتكم', 'Thank you for visiting');
  String get pickupStub => _pick('قسيمة الاستلام', 'Pickup stub');
  String get pickupHint => _pick('أظهرها عند الاستلام', 'Show it at the counter');
  String get pickupSlipNote => _pick('احتفظ بهذه الورقة، وسننادي رقمك حين يجهز طلبك.', 'Keep this slip, we will call your number when your order is ready.');
  String get payOnPickup => _pick('المطلوب عند الاستلام', 'To pay at pickup');
  String get nextVisitCoupon => _pick('كوبون زيارتك القادمة', 'Next visit coupon');
  String get off => _pick('خصم', 'OFF');
  String get printedOffline => _pick('طُبع بدون إنترنت', 'Printed offline');
  String get menuQrTitle => _pick('اطلب أونلاين في المرة القادمة', 'Order online next time');
  String get menuQrHint => _pick('امسح الكود لفتح المنيو.', 'Scan to open the menu.');
  String get paymentQrTitle => _pick('ادفع بالكود', 'Pay by QR');
  String get paymentQrHint => _pick('امسح الكود من تطبيق البنك.', 'Scan it with your bank app.');

  String greeting(String name, DateTime at) {
    if (at.hour < 12) return _pick('صباح الخير يا $name', 'Good morning, $name');
    if (at.hour < 17) return _pick('نهارك سعيد يا $name', 'Good afternoon, $name');
    return _pick('مساء الخير يا $name', 'Good evening, $name');
  }

  String visits(int count) => count <= 1
      ? _pick('أهلًا بك في أول زيارة', 'Welcome on your first visit')
      : _pick('هذه زيارتك رقم $count، أهلًا بك دائمًا', 'Visit no. $count. Always good to see you');

  String saved(String amount) => _pick('وفّرت اليوم $amount $currency', 'You saved $amount $currency today');

  String loyaltyLeft(int left, String reward) => left == 0
      ? _pick('مبروك! هذه الزيارة عليها $reward', 'Congrats! This visit earns you $reward')
      : _pick('باقٍ $left زيارات وتحصل على $reward', '$left more visits to get $reward');

  String loyaltyInvite(int goal, String reward) =>
      _pick('سجّل رقمك مع الكاشير: كل $goal زيارات تحصل على $reward', 'Leave your number: every $goal visits earn you $reward');

  String coupon({required String validUntil, String? minOrder}) => minOrder == null
      ? _pick('على أي طلب · صالح حتى $validUntil', 'On any order · valid until $validUntil')
      : _pick('على أي طلب فوق $minOrder $currency · صالح حتى $validUntil',
          'On any order over $minOrder $currency · valid until $validUntil');

  String orderType(PosOrder order) {
    final label = order.orderTypeLabel;
    if (!english) return label;
    return switch (label) {
      'توصيل' => 'Delivery',
      'تيك أواي' => 'Takeaway',
      'صالة' => 'Dine-in',
      _ => label,
    };
  }

  String paymentMethod(OrderPayment payment) {
    if (!english) return payment.methodLabel;
    return switch (payment.method.toLowerCase()) {
      'cash' => 'Cash',
      'card' => 'Card',
      'online' || 'wallet' => 'E-wallet',
      'instapay' => 'InstaPay',
      _ => payment.method,
    };
  }

  String clock(DateTime at) {
    final hour = at.hour % 12 == 0 ? 12 : at.hour % 12;
    final minute = at.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${at.hour < 12 ? _pick('ص', 'AM') : _pick('م', 'PM')}';
  }

  // The server's number can be ORD_2026_12_13_2315_00004; the counter at its end is what people call out.
  static String shortNumber(String number) {
    final tail = number.split(RegExp(r'[_\-/ ]')).last;
    final counter = int.tryParse(tail);
    return counter == null ? number : '$counter';
  }

  static String day(DateTime at) =>
      '${at.day.toString().padLeft(2, '0')}/${at.month.toString().padLeft(2, '0')}/${at.year}';
}

// SUMMARY
// Every word printed on the customer receipt in Arabic and English: labels, the time-of-day greeting,
// visits, savings, loyalty and coupon lines, the short order number called out to customers, order types, payment methods, and the date and time.
