import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:qr/qr.dart';

import '../../../core/money.dart';
import '../../orders/domain/models.dart';
import '../domain/receipt_options.dart';
import '../domain/receipt_texts.dart';

const _ink = Color(0xFF000000);
const _paper = Color(0xFFFFFFFF);

class ReceiptArtwork {
  const ReceiptArtwork({
    required this.order,
    required this.options,
    required this.printedAt,
    this.restaurantName = '',
    this.deviceName = '',
    this.logo,
    this.paymentQr,
    this.visits,
  });

  final PosOrder order;
  final ReceiptOptions options;
  final DateTime printedAt;
  final String restaurantName;
  final String deviceName;
  final ui.Image? logo;
  final ui.Image? paymentQr;

  /// The customer's orders so far, this one included; null when the order has no known customer.
  final int? visits;
}

class ReceiptPaper extends StatelessWidget {
  const ReceiptPaper({super.key, required this.art, required this.width});

  final ReceiptArtwork art;

  /// Printable dots across the paper; every size on the receipt follows it.
  final double width;

  @override
  Widget build(BuildContext context) {
    final options = art.options;
    final texts = ReceiptTexts(english: options.english);
    final s = width / 480;
    return Directionality(
      textDirection: options.english ? TextDirection.ltr : TextDirection.rtl,
      child: DefaultTextStyle(
        style: TextStyle(fontFamily: 'Readex Pro', color: _ink, fontSize: 16 * s, height: 1.45),
        child: Container(
          width: width,
          color: _paper,
          padding: EdgeInsets.fromLTRB(14 * s, 18 * s, 14 * s, 22 * s),
          child: _Body(art: art, texts: texts, s: s),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.art, required this.texts, required this.s});

  final ReceiptArtwork art;
  final ReceiptTexts texts;
  final double s;

  PosOrder get order => art.order;
  ReceiptOptions get options => art.options;

  String _money(Money value) => value.format(grouping: false);

  @override
  Widget build(BuildContext context) {
    final greeting = _greeting();
    final dailyLine = options.dailyLine(art.printedAt);
    final coupon = options.coupon;
    final loyalty = options.loyalty;
    final qr = _qr();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _header(),
        ?greeting,
        SizedBox(height: 14 * s),
        _orderBadge(),
        SizedBox(height: 12 * s),
        _facts(),
        ReceiptDashed(s: s),
        _items(),
        _Rule(s: s, thickness: 1),
        ..._totals(),
        ..._payment(),
        if (options.savings && (order.discount ?? Money.zero) > Money.zero) _savings(),
        ?_customer(),
        if (loyalty != null) ...[ReceiptDashed(s: s), _loyalty(loyalty, art.visits)],
        if (dailyLine != null) _quote(dailyLine),
        if (options.signature.isNotEmpty) _signature(),
        if (coupon != null) ...[SizedBox(height: 18 * s), _coupon(coupon)],
        if (qr != null) ...[ReceiptDashed(s: s), qr],
        SizedBox(height: 12 * s),
        Text(texts.thanks, textAlign: TextAlign.center, style: TextStyle(fontSize: 16 * s, fontWeight: FontWeight.w600)),
        if (options.footerText.isNotEmpty)
          Text(options.footerText, textAlign: TextAlign.center, style: TextStyle(fontSize: 13 * s)),
        if (options.pickupStub && order.orderTypeLabel != 'صالة') _pickupStub(),
        _signOff(),
      ],
    );
  }

  Widget _header() {
    final name = options.restaurantName.isNotEmpty ? options.restaurantName : art.restaurantName;
    final details = [
      if (options.shows('show_branch_name') && options.branchName.isNotEmpty) options.branchName,
      if (options.shows('show_branch_address') && options.branchAddress.isNotEmpty) options.branchAddress,
    ].join(' · ');
    final ids = [
      // Marked left-to-right so a phone number keeps its digit groups in order on an Arabic receipt.
      if (options.phone.isNotEmpty) '\u200E${options.phone}\u200E',
      if (options.shows('show_vat_number') && options.vatNumber.isNotEmpty) '${texts.tax} ${options.vatNumber}',
      if (options.shows('show_cr_number') && options.crNumber.isNotEmpty) 'CR ${options.crNumber}',
    ].join(' · ');
    final showLogo = options.shows('show_restaurant_logo');
    final showName = options.shows('show_restaurant_name') && name.isNotEmpty;
    return Container(
      padding: EdgeInsets.only(bottom: 12 * s),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: _ink, width: 2 * s))),
      child: Row(
        children: [
          if (showLogo) ...[_mark(name), SizedBox(width: 12 * s)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showName) Text(name, style: TextStyle(fontSize: 25 * s, fontWeight: FontWeight.w700, height: 1.2)),
                if (details.isNotEmpty) Text(details, style: TextStyle(fontSize: 12.5 * s)),
                if (ids.isNotEmpty) Text(ids, style: TextStyle(fontSize: 12.5 * s)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // The uploaded logo, or the restaurant's initials in its place.
  Widget _mark(String name) {
    final size = 74 * s;
    final logo = art.logo;
    if (logo != null) return SizedBox(width: size, height: size, child: RawImage(image: logo, fit: BoxFit.contain));
    final initials = name.split(RegExp(r'\s+')).where((word) => word.isNotEmpty).take(2).map((word) => word.characters.first).join();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(border: Border.all(color: _ink, width: 2.5 * s), borderRadius: BorderRadius.circular(18 * s)),
      child: Text(initials, style: TextStyle(fontSize: 30 * s, fontWeight: FontWeight.w700)),
    );
  }

  Widget? _greeting() {
    final name = (order.customerName ?? '').trim();
    if (!options.greeting || name.isEmpty) return null;
    return Padding(
      padding: EdgeInsets.only(top: 14 * s),
      child: Column(
        children: [
          Text(texts.greeting(name.split(' ').first, art.printedAt), style: TextStyle(fontSize: 21 * s, fontWeight: FontWeight.w700)),
          if (art.visits != null) Text(texts.visits(art.visits!), style: TextStyle(fontSize: 13.5 * s)),
        ],
      ),
    );
  }

  Widget _orderBadge() {
    final showType = options.shows('show_order_type');
    return Container(
      decoration: BoxDecoration(border: Border.all(color: _ink, width: 2 * s), borderRadius: BorderRadius.circular(12 * s)),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 4 * s),
                child: Column(
                  children: [
                    Text(texts.orderNo, style: TextStyle(fontSize: 12 * s)),
                    Text(ReceiptTexts.shortNumber(order.orderNumber), style: TextStyle(fontSize: 34 * s, fontWeight: FontWeight.w700, height: 1.1)),
                    if (ReceiptTexts.shortNumber(order.orderNumber) != order.orderNumber)
                      Text(order.orderNumber, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 11 * s)),
                  ],
                ),
              ),
            ),
            if (showType)
              Container(
                color: _ink,
                padding: EdgeInsets.symmetric(horizontal: 14 * s),
                alignment: Alignment.center,
                child: Text(texts.orderType(order), style: TextStyle(color: _paper, fontSize: 16 * s, fontWeight: FontWeight.w700)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _facts() {
    final at = order.createdAt ?? art.printedAt;
    final facts = <(String, String)>[
      (texts.date, ReceiptTexts.day(at)),
      (texts.time, texts.clock(at)),
      if (options.shows('show_table_number') && (order.tableName ?? '').isNotEmpty) (texts.table, order.tableName!),
      if (options.shows('show_total_guest') && order.orderTypeLabel == 'صالة') (texts.guests, '${order.pax}'),
      if ((order.cashierName ?? '').isNotEmpty) (texts.cashier, order.cashierName!),
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, value) in facts)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12.5 * s)),
              Text(value, style: TextStyle(fontSize: 15 * s, fontWeight: FontWeight.w600)),
            ],
          ),
      ],
    );
  }

  Widget _items() {
    final best = options.bestSeller ? options.bestSellerIds : const <int>{};
    final small = TextStyle(fontSize: 13 * s);
    Widget row(Widget quantity, Widget name, Widget amount) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 44 * s, child: quantity),
            Expanded(child: name),
            SizedBox(width: 90 * s, child: Align(alignment: AlignmentDirectional.centerEnd, child: amount)),
          ],
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.only(bottom: 5 * s),
          margin: EdgeInsets.only(bottom: 8 * s),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: _ink, width: 1 * s))),
          child: DefaultTextStyle.merge(
            style: TextStyle(fontSize: 12 * s, fontWeight: FontWeight.w700),
            child: row(Text(texts.quantity), Text(texts.item), Text(texts.amount)),
          ),
        ),
        for (final item in order.items)
          Padding(
            padding: EdgeInsets.only(bottom: 8 * s),
            child: row(
              Text('${item.quantity}×', style: TextStyle(fontSize: 16 * s, fontWeight: FontWeight.w600)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(TextSpan(children: [
                    TextSpan(text: item.name, style: TextStyle(fontSize: 16 * s, fontWeight: FontWeight.w500)),
                    if (best.contains(item.menuItemId))
                      WidgetSpan(alignment: PlaceholderAlignment.middle, child: _Tag(label: texts.bestSeller, s: s, mark: _Mark.star)),
                  ])),
                  if (item.quantity > 1) Text('${_money(item.price)} ${texts.each}', style: small),
                  if ((item.variationName ?? '').isNotEmpty) Text(item.variationName!, style: small),
                  for (final modifier in item.modifiers) Text('+ $modifier', style: small),
                  if ((item.note ?? '').isNotEmpty) Text('• ${item.note}', style: small),
                ],
              ),
              _Amount(_money(item.total), style: TextStyle(fontSize: 16 * s, fontWeight: FontWeight.w500)),
            ),
          ),
      ],
    );
  }

  List<Widget> _totals() {
    Widget line(String label, Money value, {bool minus = false}) => Padding(
          padding: EdgeInsets.symmetric(vertical: 2 * s),
          child: Row(children: [
            Expanded(child: Text(label, style: TextStyle(fontSize: 15 * s))),
            _Amount('${minus ? '−' : ''}${_money(value)}', style: TextStyle(fontSize: 15 * s)),
          ]),
        );
    bool positive(Money? value) => value != null && value > Money.zero;
    return [
      if (positive(order.subTotal)) line(texts.subtotal, order.subTotal!),
      if (positive(order.discount)) line(texts.discount, order.discount!, minus: true),
      if (positive(order.chargesTotal)) line(texts.service, order.chargesTotal!),
      if (options.shows('show_tax') && positive(order.taxTotal)) line(texts.tax, order.taxTotal!),
      if (positive(order.deliveryFee)) line(texts.delivery, order.deliveryFee!),
      _Rule(s: s, thickness: 3),
      Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(child: Text(texts.total, style: TextStyle(fontSize: 18 * s, fontWeight: FontWeight.w700))),
          _Amount(_money(order.total), style: TextStyle(fontSize: 32 * s, fontWeight: FontWeight.w700)),
          SizedBox(width: 6 * s),
          Text(texts.currency, style: TextStyle(fontSize: 14 * s, fontWeight: FontWeight.w600)),
        ],
      ),
      _Rule(s: s, thickness: 3),
    ];
  }

  List<Widget> _payment() {
    final details = options.shows('show_payment_details');
    final status = options.shows('show_payment_status');
    if (!details && !status) return const [];
    final paid = order.isPaid;
    final change = order.amountPaid - order.total;
    Widget line(String label, Money value, {bool bold = false}) => Row(children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: 14.5 * s, fontWeight: bold ? FontWeight.w700 : FontWeight.w400))),
          _Amount(_money(value), style: TextStyle(fontSize: 14.5 * s, fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
        ]);
    return [
      if (status)
        Center(
          child: Container(
            margin: EdgeInsets.symmetric(vertical: 6 * s),
            padding: EdgeInsets.symmetric(horizontal: 16 * s, vertical: 2 * s),
            decoration: BoxDecoration(
              color: paid ? _ink : _paper,
              border: Border.all(color: _ink, width: 2.5 * s),
              borderRadius: BorderRadius.circular(6 * s),
            ),
            child: Text(paid ? texts.paid : texts.unpaid,
                style: TextStyle(color: paid ? _paper : _ink, fontSize: 17 * s, fontWeight: FontWeight.w700)),
          ),
        ),
      if (details) ...[
        for (final payment in order.payments.where((payment) => !payment.refunded)) line(texts.paymentMethod(payment), payment.amount),
        if (change > Money.zero) line(texts.change, change, bold: true),
        if (order.balance > Money.zero) line(texts.due, order.balance, bold: true),
      ],
    ];
  }

  Widget _savings() => Container(
        margin: EdgeInsets.only(top: 12 * s),
        padding: EdgeInsets.symmetric(horizontal: 12 * s, vertical: 8 * s),
        decoration: BoxDecoration(border: Border.all(color: _ink, width: 2 * s), borderRadius: BorderRadius.circular(12 * s)),
        child: Row(children: [
          Container(
            width: 34 * s,
            height: 34 * s,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: _ink, shape: BoxShape.circle),
            child: Text('%', style: TextStyle(color: _paper, fontSize: 17 * s, fontWeight: FontWeight.w700)),
          ),
          SizedBox(width: 10 * s),
          Expanded(child: Text(texts.saved(_money(order.discount!)), style: TextStyle(fontSize: 15 * s, fontWeight: FontWeight.w600))),
        ]),
      );

  Widget? _customer() {
    final delivery = order.orderTypeLabel == 'توصيل';
    final name = options.shows('show_customer_name') ? (order.customerName ?? '').trim() : '';
    final phone = options.shows('show_customer_phone') ? (order.customerPhone ?? '').trim() : '';
    final address = options.shows('show_customer_address') && delivery ? (order.deliveryAddress ?? '').trim() : '';
    if (name.isEmpty && phone.isEmpty && address.isEmpty) return null;
    // A dine-in or takeaway customer is already greeted at the top.
    if (!delivery && options.greeting) return null;
    return Container(
      margin: EdgeInsets.only(top: 14 * s),
      padding: EdgeInsets.symmetric(horizontal: 12 * s, vertical: 8 * s),
      decoration: BoxDecoration(border: Border.all(color: _ink, width: 1.5 * s), borderRadius: BorderRadius.circular(10 * s)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(delivery ? texts.deliverTo : texts.customer, style: TextStyle(fontSize: 12 * s, fontWeight: FontWeight.w700)),
          if (name.isNotEmpty || phone.isNotEmpty)
            Text([name, phone].where((part) => part.isNotEmpty).join(' · '), style: TextStyle(fontSize: 16 * s, fontWeight: FontWeight.w700)),
          if (address.isNotEmpty) Text(address, style: TextStyle(fontSize: 14 * s)),
          if (delivery && (order.note ?? '').isNotEmpty) Text('• ${order.note}', style: TextStyle(fontSize: 13 * s)),
        ],
      ),
    );
  }

  Widget _loyalty(ReceiptLoyalty loyalty, int? visits) {
    // Without a known customer there is no card to stamp, so the offer itself is printed.
    if (visits == null) {
      return Text(texts.loyaltyInvite(loyalty.goal, loyalty.reward), textAlign: TextAlign.center, style: TextStyle(fontSize: 14 * s, fontWeight: FontWeight.w600));
    }
    final stamped = visits % loyalty.goal == 0 ? loyalty.goal : visits % loyalty.goal;
    final dot = 26 * s;
    return Column(children: [
      Wrap(
        spacing: 6 * s,
        runSpacing: 6 * s,
        alignment: WrapAlignment.center,
        children: [
          for (var i = 1; i <= loyalty.goal; i++)
            Container(
              width: dot,
              height: dot,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: i <= stamped ? _ink : _paper,
                shape: BoxShape.circle,
                border: Border.all(color: _ink, width: 2 * s),
              ),
              child: i <= stamped
                  ? _Glyph(_Mark.star, size: 13 * s, color: _paper)
                  : Text('$i', style: TextStyle(fontSize: 12 * s, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
      SizedBox(height: 6 * s),
      Text(texts.loyaltyLeft(loyalty.goal - stamped, loyalty.reward), textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5 * s)),
    ]);
  }

  Widget _quote(String line) => Container(
        margin: EdgeInsets.only(top: 14 * s),
        padding: EdgeInsets.symmetric(vertical: 8 * s, horizontal: 10 * s),
        decoration: BoxDecoration(border: Border.all(color: _ink, width: 2 * s), borderRadius: BorderRadius.circular(12 * s)),
        child: Text(line, textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5 * s, fontWeight: FontWeight.w500)),
      );

  Widget _signature() => Padding(
        padding: EdgeInsets.only(top: 12 * s),
        child: Text(options.signature, textAlign: TextAlign.center, style: TextStyle(fontSize: 19 * s, fontWeight: FontWeight.w600)),
      );

  Widget _coupon(ReceiptCoupon coupon) {
    final until = art.printedAt.add(Duration(days: coupon.days));
    final minOrder = coupon.minOrder;
    return Container(
      padding: EdgeInsets.all(12 * s),
      decoration: BoxDecoration(border: Border.all(color: _ink, width: 2 * s), borderRadius: BorderRadius.circular(14 * s)),
      child: Row(children: [
        Column(children: [
          Text('${coupon.percent}%', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 38 * s, fontWeight: FontWeight.w700, height: 1)),
          Text(texts.off, style: TextStyle(fontSize: 13 * s, fontWeight: FontWeight.w600)),
        ]),
        Container(width: 2 * s, height: 56 * s, color: _ink, margin: EdgeInsets.symmetric(horizontal: 12 * s)),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(texts.nextVisitCoupon, style: TextStyle(fontSize: 15 * s, fontWeight: FontWeight.w700)),
            Text(
              texts.coupon(
                validUntil: ReceiptTexts.day(until),
                minOrder: minOrder == null || minOrder <= 0 ? null : minOrder.toStringAsFixed(0),
              ),
              style: TextStyle(fontSize: 12.5 * s),
            ),
            SizedBox(height: 4 * s),
            _Tag(label: coupon.code, s: s, large: true),
          ]),
        ),
      ]),
    );
  }

  Widget? _qr() {
    final size = 92 * s;
    final (Widget? code, String title, String hint) = switch (options.qr) {
      ReceiptQr.menu when options.menuUrl != null =>
        (CustomPaint(size: Size.square(size), painter: _QrPainter(options.menuUrl!)), texts.menuQrTitle, texts.menuQrHint),
      ReceiptQr.payment when art.paymentQr != null =>
        (SizedBox.square(dimension: size, child: RawImage(image: art.paymentQr, fit: BoxFit.contain)), texts.paymentQrTitle, texts.paymentQrHint),
      _ => (null, '', ''),
    };
    if (code == null) return null;
    return Row(children: [
      code,
      SizedBox(width: 12 * s),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontSize: 15 * s, fontWeight: FontWeight.w700)),
          Text(hint, style: TextStyle(fontSize: 13 * s)),
        ]),
      ),
    ]);
  }

  Widget _pickupStub() => Padding(
        padding: EdgeInsets.only(top: 16 * s),
        child: Column(children: [
          ReceiptDashed(s: s),
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(texts.pickupStub, style: TextStyle(fontSize: 15 * s, fontWeight: FontWeight.w600)),
                Text(texts.pickupHint, style: TextStyle(fontSize: 12.5 * s)),
              ]),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10 * s, vertical: 4 * s),
              decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(8 * s)),
              child: Text(texts.orderType(order), style: TextStyle(color: _paper, fontSize: 13.5 * s, fontWeight: FontWeight.w600)),
            ),
            SizedBox(width: 12 * s),
            Text(ReceiptTexts.shortNumber(order.orderNumber), style: TextStyle(fontSize: 40 * s, fontWeight: FontWeight.w700, height: 1)),
          ]),
          SizedBox(height: 10 * s),
        ]),
      );

  Widget _signOff() {
    final device = [
      if (art.deviceName.isNotEmpty) art.deviceName,
      if (order.isOffline) texts.printedOffline,
    ].join(' · ');
    return Column(children: [
      _Rule(s: s, thickness: 1),
      Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Made with', style: TextStyle(fontSize: 13 * s, fontWeight: FontWeight.w700)),
            Padding(padding: EdgeInsets.symmetric(horizontal: 4 * s), child: _Glyph(_Mark.heart, size: 12 * s)),
            Text('by', style: TextStyle(fontSize: 13 * s, fontWeight: FontWeight.w700)),
            SizedBox(width: 6 * s),
            _Tag(label: 'iCodet', s: s, large: true),
          ],
        ),
      ),
      SizedBox(height: 3 * s),
      Text('SMART RESTAURANT SOLUTIONS', style: TextStyle(fontSize: 10 * s, letterSpacing: 2.4 * s)),
      if (device.isNotEmpty) Text(device, style: TextStyle(fontSize: 10.5 * s)),
    ]);
  }
}

class _Amount extends StatelessWidget {
  const _Amount(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Text(text, textDirection: TextDirection.ltr, style: style);
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.s, this.large = false, this.mark});

  final String label;
  final double s;
  final bool large;
  final _Mark? mark;

  @override
  Widget build(BuildContext context) => Container(
        margin: EdgeInsetsDirectional.only(start: large ? 0 : 6 * s),
        padding: EdgeInsets.symmetric(horizontal: 6 * s),
        decoration: BoxDecoration(border: Border.all(color: _ink, width: 1.5 * s), borderRadius: BorderRadius.circular(5 * s)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (mark != null) ...[_Glyph(mark!, size: 10 * s), SizedBox(width: 3 * s)],
          Text(label, style: TextStyle(fontSize: (large ? 14 : 11) * s, fontWeight: FontWeight.w700, letterSpacing: large ? 1.5 * s : 0)),
        ]),
      );
}

class _Rule extends StatelessWidget {
  const _Rule({required this.s, required this.thickness});

  final double s;
  final double thickness;

  @override
  Widget build(BuildContext context) =>
      Container(height: thickness * s, color: _ink, margin: EdgeInsets.symmetric(vertical: 10 * s));
}

class ReceiptDashed extends StatelessWidget {
  const ReceiptDashed({super.key, required this.s});

  final double s;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(vertical: 12 * s),
        child: CustomPaint(size: Size.fromHeight(1.5 * s), painter: _DashPainter(s)),
      );
}

// The receipt font has no star or heart, so they are drawn.
enum _Mark { star, heart }

class _Glyph extends StatelessWidget {
  const _Glyph(this.mark, {required this.size, this.color = _ink});

  final _Mark mark;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _GlyphPainter(mark, color));
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.mark, this.color);

  final _Mark mark;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final path = Path();
    if (mark == _Mark.star) {
      for (var i = 0; i < 10; i++) {
        final radius = i.isEven ? w / 2 : w / 5;
        final angle = -math.pi / 2 + i * math.pi / 5;
        final point = Offset(w / 2 + radius * math.cos(angle), w / 2 + radius * math.sin(angle));
        i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
      }
    } else {
      path
        ..moveTo(w / 2, w * .92)
        ..cubicTo(-w * .2, w * .4, w * .2, -w * .15, w / 2, w * .25)
        ..cubicTo(w * .8, -w * .15, w * 1.2, w * .4, w / 2, w * .92);
    }
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_GlyphPainter old) => old.mark != mark || old.color != color;
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.s);

  final double s;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = _ink;
    for (var x = 0.0; x < size.width; x += 9 * s) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 5 * s, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.s != s;
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.data);

  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final image = QrImage(QrCode(payload: QrPayload.fromString(data)));
    final cell = size.width / image.moduleCount;
    final paint = Paint()..color = _ink;
    for (var row = 0; row < image.moduleCount; row++) {
      for (var column = 0; column < image.moduleCount; column++) {
        if (image.isDark(row, column)) {
          canvas.drawRect(Rect.fromLTWH(column * cell, row * cell, cell + .5, cell + .5), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.data != data;
}

// SUMMARY
// The customer receipt as printed: the restaurant header with its logo or initials, a greeting by name,
// the order number and type, the items with best-seller tags, totals, payment, savings, delivery details,
// loyalty card, daily line, chef signature, next-visit coupon, QR, pickup stub and the iCodet sign-off,
// in Arabic or English, drawn in black on white at the printer's width.
