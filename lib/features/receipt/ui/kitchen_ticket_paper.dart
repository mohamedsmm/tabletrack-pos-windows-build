import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

import '../../orders/domain/models.dart';
import '../domain/receipt_texts.dart';
import 'receipt_paper.dart';

const _ink = Color(0xFF000000);
const _paper = Color(0xFFFFFFFF);

class KitchenTicketPaper extends StatelessWidget {
  const KitchenTicketPaper({
    super.key,
    required this.order,
    required this.lines,
    required this.printedAt,
    required this.width,
    this.station = '',
  });

  final PosOrder order;
  final List<OrderLine> lines;
  final DateTime printedAt;
  final double width;
  final String station;

  @override
  Widget build(BuildContext context) {
    final s = width / 480;
    final texts = const ReceiptTexts(english: false);
    final table = (order.tableName ?? '').trim();
    final pieces = lines.fold<int>(0, (sum, line) => sum + line.quantity);
    final orderNote = (order.note ?? '').trim();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTextStyle(
        style: TextStyle(fontFamily: T.family, fontFamilyFallback: T.fallback, color: _ink, fontSize: 16 * s, height: 1.35),
        child: Container(
          width: width,
          color: _paper,
          padding: EdgeInsets.fromLTRB(12 * s, 12 * s, 12 * s, 20 * s),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14 * s, vertical: 8 * s),
                decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(10 * s)),
                child: Row(children: [
                  Expanded(
                    child: Text(
                      table.isEmpty ? texts.orderType(order) : '${texts.orderType(order)} · $table',
                      style: TextStyle(color: _paper, fontSize: 24 * s, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Text('#${ReceiptTexts.shortNumber(order.orderNumber)}',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(color: _paper, fontSize: 34 * s, fontWeight: FontWeight.w600, height: 1.1)),
                ]),
              ),
              SizedBox(height: 8 * s),
              Row(children: [
                Text(texts.clock(printedAt), style: TextStyle(fontSize: 15 * s, fontWeight: FontWeight.w500)),
                if ((order.cashierName ?? '').isNotEmpty) Text('  ·  ${order.cashierName}', style: TextStyle(fontSize: 14 * s)),
                const Spacer(),
                if (station.isNotEmpty) Text(station, style: TextStyle(fontSize: 14 * s)),
              ]),
              ReceiptDashed(s: s),
              for (final line in lines) _line(line, s),
              if (orderNote.isNotEmpty) _note('ملاحظة على الطلب: $orderNote', s),
              ReceiptDashed(s: s),
              Text('$pieces قطعة · ${lines.length} صنف', textAlign: TextAlign.center, style: TextStyle(fontSize: 14 * s)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _line(OrderLine line, double s) {
    final details = [
      if ((line.variationName ?? '').isNotEmpty) line.variationName!,
      for (final modifier in line.modifiers) '+ $modifier',
    ];
    final note = (line.note ?? '').trim();
    return Padding(
      padding: EdgeInsets.only(bottom: 12 * s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 54 * s,
            padding: EdgeInsets.symmetric(vertical: 2 * s),
            alignment: Alignment.center,
            decoration: BoxDecoration(border: Border.all(color: _ink, width: 2.5 * s), borderRadius: BorderRadius.circular(8 * s)),
            child: Text('${line.quantity}', style: TextStyle(fontSize: 26 * s, fontWeight: FontWeight.w600, height: 1.15)),
          ),
          SizedBox(width: 12 * s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.name, style: TextStyle(fontSize: 22 * s, fontWeight: FontWeight.w500, height: 1.25)),
                for (final detail in details) Text(detail, style: TextStyle(fontSize: 16 * s)),
                if (note.isNotEmpty) _note(note, s),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Notes are what the kitchen misses most, so they sit in a box of their own.
  Widget _note(String text, double s) => Container(
        margin: EdgeInsets.only(top: 6 * s),
        padding: EdgeInsets.symmetric(horizontal: 10 * s, vertical: 5 * s),
        decoration: BoxDecoration(border: Border.all(color: _ink, width: 2 * s), borderRadius: BorderRadius.circular(8 * s)),
        child: Text(text, style: TextStyle(fontSize: 17 * s, fontWeight: FontWeight.w500)),
      );
}

// SUMMARY
// The kitchen ticket as printed: a black band with the order type, table and short order number,
// the time, cashier and station, then each item with a large boxed quantity, its options and its
// note in a box, the order note, and the count of pieces and items.
