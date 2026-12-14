import 'package:flutter/material.dart';

import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../orders/domain/models.dart';
import '../../shift/domain/models.dart';
import '../domain/receipt_texts.dart';
import 'receipt_paper.dart';

const _ink = Color(0xFF000000);
const _paper = Color(0xFFFFFFFF);

class ShiftReportPaper extends StatelessWidget {
  const ShiftReportPaper({
    super.key,
    required this.session,
    required this.printedAt,
    required this.width,
    this.counted,
    this.movements = const [],
    this.restaurantName = '',
    this.branchName = '',
    this.deviceName = '',
  });

  final CashSession session;
  final DateTime printedAt;
  final double width;

  // Null for the mid-shift X report: nothing has been counted yet.
  final Money? counted;
  final List<CashMovement> movements;
  final String restaurantName;
  final String branchName;
  final String deviceName;

  @override
  Widget build(BuildContext context) {
    final s = width / 480;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTextStyle(
        style: TextStyle(fontFamily: T.family, fontFamilyFallback: T.fallback, color: _ink, fontSize: 15 * s, height: 1.4),
        child: Container(
          width: width,
          color: _paper,
          padding: EdgeInsets.fromLTRB(14 * s, 14 * s, 14 * s, 22 * s),
          child: _Report(paper: this, s: s),
        ),
      ),
    );
  }
}

class _Report extends StatelessWidget {
  const _Report({required this.paper, required this.s});

  final ShiftReportPaper paper;
  final double s;

  CashSession get session => paper.session;
  Money? get counted => paper.counted;
  bool get closing => counted != null;

  String _money(Money value) => value.format();

  @override
  Widget build(BuildContext context) {
    final texts = const ReceiptTexts(english: false);
    final extraMovements = [
      for (final movement in paper.movements)
        if (!const {'cash_sale', 'card_sale', 'opening_float'}.contains(movement.kind.toLowerCase())) movement,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (paper.restaurantName.isNotEmpty)
          Text(paper.restaurantName, textAlign: TextAlign.center, style: TextStyle(fontSize: 22 * s, fontWeight: FontWeight.w500)),
        if (paper.branchName.isNotEmpty) Text(paper.branchName, textAlign: TextAlign.center, style: TextStyle(fontSize: 13 * s)),
        SizedBox(height: 10 * s),
        _band(),
        SizedBox(height: 10 * s),
        _facts(texts),
        _section('ملخص المبيعات'),
        _salesSummary(),
        if (session.paymentMethods.isNotEmpty) ...[_section('المبيعات حسب طريقة الدفع'), _payments()],
        _section('حركة النقدية في الدرج'),
        _drawer(),
        if (closing) ...[SizedBox(height: 12 * s), _countResult()],
        if (extraMovements.isNotEmpty) ...[_section('الإيداعات والمسحوبات'), _movements(texts, extraMovements)],
        if (session.openOrders.isNotEmpty) ...[_section('طلبات لم تُحصّل بعد'), _openOrders()],
        SizedBox(height: 22 * s),
        _signatures(),
        SizedBox(height: 14 * s),
        Text(
          [
            'طُبع ${ReceiptTexts.day(paper.printedAt)} ${texts.clock(paper.printedAt)}',
            if (paper.deviceName.isNotEmpty) paper.deviceName,
          ].join(' · '),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11 * s),
        ),
      ],
    );
  }

  Widget _band() => Container(
        padding: EdgeInsets.symmetric(horizontal: 14 * s, vertical: 8 * s),
        decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(10 * s)),
        child: Column(children: [
          Text(closing ? 'تقرير إغلاق الوردية (Z)' : 'تقرير منتصف الوردية (X)',
              style: TextStyle(color: _paper, fontSize: 20 * s, fontWeight: FontWeight.w500)),
          Text(closing ? 'الأرقام النهائية للوردية بعد عدّ الدرج' : 'لقطة للأرقام الآن، والوردية ما زالت مفتوحة',
              style: TextStyle(color: _paper, fontSize: 12 * s)),
        ]),
      );

  Widget _facts(ReceiptTexts texts) {
    final opened = session.openedAt;
    final end = paper.printedAt;
    String stamp(DateTime at) => '${ReceiptTexts.day(at)}  ${texts.clock(at)}';
    final facts = <(String, String)>[
      if ((session.openedByName ?? '').isNotEmpty) ('الكاشير', session.openedByName!),
      if ((session.deviceName ?? '').isNotEmpty) ('الدرج', session.deviceName!),
      if (opened != null) ('بداية الوردية', stamp(opened)),
      (closing ? 'نهاية الوردية' : 'وقت التقرير', stamp(end)),
      if (opened != null) ('المدة', _duration(end.difference(opened))),
    ];
    return Column(children: [for (final (label, value) in facts) _row(label, value)]);
  }

  String _duration(Duration span) {
    final hours = span.inHours;
    final minutes = span.inMinutes % 60;
    return hours == 0 ? '$minutes دقيقة' : '$hours ساعة و$minutes دقيقة';
  }

  Widget _salesSummary() {
    final orders = session.ordersCount;
    final average = orders == 0 ? Money.zero : Money(session.salesTotal.minor ~/ orders);
    final net = session.salesTotal - session.refunds;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Center(child: Text('إجمالي المبيعات', style: TextStyle(fontSize: 13 * s))),
      Center(child: _amount(session.salesTotal, size: 32, weight: FontWeight.w600)),
      SizedBox(height: 8 * s),
      Row(children: [
        _stat('الطلبات', '$orders'),
        _stat('متوسط الفاتورة', _money(average)),
        _stat('ملغاة', '${session.canceledOrders}'),
      ]),
      SizedBox(height: 8 * s),
      if (session.refunds > Money.zero) _row('المرتجعات', '− ${_money(session.refunds)}'),
      _row('صافي المبيعات', _money(net), strong: true),
      _hint('صافي المبيعات = إجمالي المبيعات − المرتجعات'),
    ]);
  }

  Widget _payments() {
    final total = session.paymentMethods.fold<int>(0, (sum, row) => sum + row.amount.minor);
    return Column(children: [
      for (final row in session.paymentMethods)
        Padding(
          padding: EdgeInsets.only(bottom: 8 * s),
          child: Column(children: [
            Row(children: [
              Expanded(child: Text('${paymentMethodLabel(row.method)}  ·  ${row.count} عملية', style: TextStyle(fontSize: 15 * s))),
              _amount(row.amount, size: 15, weight: FontWeight.w500),
            ]),
            SizedBox(height: 3 * s),
            _share(total == 0 ? 0 : row.amount.minor / total),
          ]),
        ),
    ]);
  }

  Widget _share(double fraction) => Container(
        height: 8 * s,
        decoration: BoxDecoration(border: Border.all(color: _ink, width: 1 * s), borderRadius: BorderRadius.circular(4 * s)),
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(widthFactor: fraction.clamp(0, 1), child: Container(color: _ink)),
      );

  Widget _drawer() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _row('رصيد الافتتاح', _money(session.openingBalance)),
        _row('+ مبيعات نقدية', _money(session.cashSales)),
        if (session.cashIn > Money.zero) _row('+ إيداعات', _money(session.cashIn)),
        if (session.cashOut > Money.zero) _row('− مسحوبات', _money(session.cashOut)),
        if (session.safeDrops > Money.zero) _row('− تحويل إلى الخزنة', _money(session.safeDrops)),
        if (session.refunds > Money.zero) _row('− مرتجعات نقدية', _money(session.refunds)),
        Container(height: 2 * s, color: _ink, margin: EdgeInsets.symmetric(vertical: 6 * s)),
        _row('النقدية المتوقعة في الدرج', _money(session.expectedCash), strong: true),
        if (session.outOfDrawerSales > Money.zero) _hint('مبيعات البطاقة والمحافظ والتطبيقات (${_money(session.outOfDrawerSales)}) لا تدخل الدرج.'),
      ]);

  Widget _countResult() {
    final difference = counted! - session.expectedCash;
    final verdict = difference.minor == 0 ? 'مطابق' : (difference.minor < 0 ? 'عجز' : 'زيادة');
    return Container(
      padding: EdgeInsets.all(12 * s),
      decoration: BoxDecoration(border: Border.all(color: _ink, width: 2.5 * s), borderRadius: BorderRadius.circular(12 * s)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _row('المتوقع', _money(session.expectedCash)),
        _row('المعدود فعليًا', _money(counted!)),
        Container(height: 1.5 * s, color: _ink, margin: EdgeInsets.symmetric(vertical: 6 * s)),
        Row(children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12 * s, vertical: 2 * s),
            decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(6 * s)),
            child: Text(verdict, style: TextStyle(color: _paper, fontSize: 17 * s, fontWeight: FontWeight.w500)),
          ),
          const Spacer(),
          if (difference.minor != 0) _amount(Money(difference.minor.abs()), size: 24, weight: FontWeight.w600),
        ]),
        _hint('الفرق = المعدود − المتوقع'),
      ]),
    );
  }

  Widget _movements(ReceiptTexts texts, List<CashMovement> list) => Column(children: [
        for (final movement in list)
          Padding(
            padding: EdgeInsets.only(bottom: 4 * s),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 70 * s, child: Text(movement.at == null ? '' : texts.clock(movement.at!), style: TextStyle(fontSize: 12.5 * s))),
              Expanded(
                child: Text(
                  [movement.kindLabel, if (movement.reasonLabel.isNotEmpty) movement.reasonLabel, if (movement.userName.isNotEmpty) movement.userName].join(' · '),
                  style: TextStyle(fontSize: 13.5 * s),
                ),
              ),
              _amount(movement.amount, size: 14, weight: FontWeight.w400),
            ]),
          ),
      ]);

  Widget _openOrders() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(session.openOrders.map((order) => '#${ReceiptTexts.shortNumber(order.number)}').join('   '), style: TextStyle(fontSize: 15 * s)),
        _hint('يجب تحصيل هذه الطلبات أو إلغاؤها قبل إغلاق الوردية.'),
      ]);

  Widget _signatures() => Row(children: [
        for (final who in const ['توقيع الكاشير', 'توقيع المدير']) ...[
          Expanded(
            child: Column(children: [
              SizedBox(height: 26 * s),
              Container(height: 1.5 * s, color: _ink),
              SizedBox(height: 3 * s),
              Text(who, style: TextStyle(fontSize: 12 * s)),
            ]),
          ),
          if (who == 'توقيع الكاشير') SizedBox(width: 24 * s),
        ],
      ]);

  Widget _section(String title) => Padding(
        padding: EdgeInsets.only(top: 6 * s),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ReceiptDashed(s: s),
          Text(title, style: TextStyle(fontSize: 16 * s, fontWeight: FontWeight.w500)),
          SizedBox(height: 6 * s),
        ]),
      );

  Widget _row(String label, String value, {bool strong = false}) => Padding(
        padding: EdgeInsets.symmetric(vertical: 1.5 * s),
        child: Row(children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: (strong ? 16 : 14.5) * s, fontWeight: strong ? FontWeight.w500 : FontWeight.w400))),
          Text(value, textDirection: TextDirection.ltr, style: TextStyle(fontSize: (strong ? 17 : 14.5) * s, fontWeight: strong ? FontWeight.w600 : FontWeight.w400)),
        ]),
      );

  Widget _stat(String label, String value) => Expanded(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 3 * s),
          padding: EdgeInsets.symmetric(vertical: 6 * s),
          decoration: BoxDecoration(border: Border.all(color: _ink, width: 1.5 * s), borderRadius: BorderRadius.circular(8 * s)),
          child: Column(children: [
            Text(label, style: TextStyle(fontSize: 11.5 * s)),
            Text(value, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 17 * s, fontWeight: FontWeight.w500)),
          ]),
        ),
      );

  Widget _amount(Money value, {required double size, required FontWeight weight}) =>
      Text(_money(value), textDirection: TextDirection.ltr, style: TextStyle(fontSize: size * s, fontWeight: weight));

  Widget _hint(String text) => Padding(
        padding: EdgeInsets.only(top: 3 * s),
        child: Text(text, style: TextStyle(fontSize: 11.5 * s, height: 1.5)),
      );
}

// SUMMARY
// The shift report as printed, for the mid-shift X and the closing Z: cashier, drawer and times,
// sales with orders, average ticket, cancellations and net, each payment method with its count and
// share, the drawer worked out line by line to the expected cash, the count against it with shortage
// or overage, cash movements, unpaid orders and signature lines, each figure explained in a short note.
