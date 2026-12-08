import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/money.dart';
import '../../../core/printing/receipt.dart';
import '../../../core/session/session.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../kitchen/domain/models.dart';
import '../../orders/controllers/providers.dart';
import '../../orders/domain/models.dart';

/// The three printed papers, built from the same `ReceiptDocument` the printer
/// receives. Every value here comes from the server or from the session; when
/// something is missing the paper shows a placeholder instead of a made-up
/// restaurant, cashier or amount.
class ReceiptScreen extends ConsumerWidget {
  const ReceiptScreen({super.key, this.printerName = 'EPSGON'});

  final String printerName;

  static const _blank = '—';

  static ReceiptDocument customerReceipt({
    PosOrder? order,
    Session? session,
  }) {
    final title = (session?.restaurantName ?? '').trim();
    final lines = <ReceiptLine>[
      if ((session?.branchName ?? '').isNotEmpty)
        ReceiptLine(session!.branchName!, align: ReceiptAlign.center),
      const ReceiptLine(''),
      const ReceiptLine('فاتورة ضريبية مبسطة',
          bold: true, align: ReceiptAlign.center),
      ReceiptLine.dividerLine,
    ];

    if (order == null) {
      lines.addAll(const [
        ReceiptLine('لا يوجد طلب لعرضه بعد', align: ReceiptAlign.center),
        ReceiptLine(''),
        ReceiptLine('تُبنى الفاتورة من الطلب الحقيقي بعد أول عملية بيع.',
            align: ReceiptAlign.center),
      ]);
      return ReceiptDocument(title: title.isEmpty ? 'إيصال' : title, lines: lines);
    }

    lines.addAll([
      ReceiptLine(ReceiptDocument.padRow('رقم الطلب', '#${order.orderNumber}')),
      ReceiptLine(ReceiptDocument.padRow(
          'النوع', order.orderTypeLabel ?? _blank)),
      ReceiptLine(ReceiptDocument.padRow(
          'الكاشير', (session?.userName ?? '').isEmpty ? _blank : session!.userName!)),
      if (order.createdAt != null)
        ReceiptLine(ReceiptDocument.padRow(
            'التاريخ', _stamp(order.createdAt!))),
      ReceiptLine.dividerLine,
      ReceiptLine(ReceiptDocument.padRow('الصنف', 'ك · المبلغ'), bold: true),
      if (order.items.isEmpty)
        ReceiptLine(ReceiptDocument.padRow('الأصناف', _blank))
      else
        for (final line in order.items)
          ReceiptLine(ReceiptDocument.padRow(
            line.name,
            '${line.quantity} · ${line.price.format()}',
          )),
      ReceiptLine.dividerLine,
      if (order.subTotal != null)
        ReceiptLine(ReceiptDocument.padRow('المجموع', order.subTotal!.format())),
      if (order.taxTotal != null)
        ReceiptLine(ReceiptDocument.padRow('الضريبة', order.taxTotal!.format())),
      ReceiptLine(ReceiptDocument.padRow('الإجمالي', order.total.format()),
          bold: true),
      if (order.amountPaid.minor > 0)
        ReceiptLine(
            ReceiptDocument.padRow('مدفوع', order.amountPaid.format())),
    ]);

    return ReceiptDocument(title: title.isEmpty ? 'إيصال' : title, lines: lines);
  }

  static ReceiptDocument kotTicket({Kot? kot}) {
    final lines = <ReceiptLine>[];
    if (kot == null) {
      lines.addAll(const [
        ReceiptLine('لا توجد تذكرة مطبخ لعرضها', align: ReceiptAlign.center),
        ReceiptLine(''),
        ReceiptLine('تُبنى التذكرة من تذكرة حقيقية بعد الإرسال للمطبخ.',
            align: ReceiptAlign.center),
      ]);
      return ReceiptDocument(title: 'تذكرة المطبخ', lines: lines);
    }
    lines.addAll([
      ReceiptLine(kot.tableName ?? kot.orderTypeName ?? _blank,
          bold: true, align: ReceiptAlign.center),
      ReceiptLine('تذكرة #${kot.number} · طلب #${kot.orderNumber}',
          align: ReceiptAlign.center),
      ReceiptLine.dividerLine,
      for (final item in kot.items)
        ReceiptLine('${item.quantity}× ${item.name}',
            bold: true, align: ReceiptAlign.center),
      ReceiptLine.dividerLine,
      if (kot.placedAt != null)
        ReceiptLine(_stamp(kot.placedAt!), align: ReceiptAlign.center),
    ]);
    return ReceiptDocument(title: 'تذكرة المطبخ', lines: lines);
  }

  static ReceiptDocument closingReport({String? shiftLabel, String? cashier}) {
    return ReceiptDocument(
      title: 'تقرير إغلاق الوردية',
      lines: [
        ReceiptLine(shiftLabel ?? _blank, align: ReceiptAlign.center),
        ReceiptLine(cashier ?? _blank, align: ReceiptAlign.center),
        ReceiptLine.dividerLine,
        const ReceiptLine(
          'أرقام الوردية تُطبع من ملخص السيرفر عند الإغلاق.',
          align: ReceiptAlign.center,
        ),
      ],
    );
  }

  static String _stamp(DateTime value) {
    String two(int number) => number.toString().padLeft(2, '0');
    return '${two(value.day)}/${two(value.month)}/${value.year} '
        '${two(value.hour)}:${two(value.minute)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final session = ref.watch(sessionProvider);
    final orders = ref.watch(ordersProvider);
    final latest = (orders.value?.orders.isNotEmpty ?? false)
        ? orders.value!.orders.first
        : null;

    return Panel(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('المطبوعات', style: T.h1.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text('ورق حراري 80 مم · كما يخرج من الطابعة',
                      style: T.small.copyWith(color: p.t4)),
                ],
              ),
              const Spacer(),
              StatusPill(label: printerName, tone: PillTone.neutral, dot: true),
              const SizedBox(width: 8),
              GhostButton(label: 'إعدادات الإيصال', height: 42, onTap: () {}),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Paper(
                    title: 'تقرير إغلاق الوردية',
                    document: closingReport(cashier: session.userName),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Paper(title: 'تذكرة المطبخ', document: kotTicket()),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Paper(
                    title: 'إيصال العميل',
                    document: customerReceipt(order: latest, session: session),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Paper extends StatelessWidget {
  const _Paper({required this.title, required this.document});

  final String title;
  final ReceiptDocument document;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Column(
      children: [
        Expanded(
          child: Container(
            width: 300,
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: p.shadow.withAlpha(31),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    document.title,
                    textAlign: TextAlign.center,
                    style: T.label.copyWith(
                      color: const Color(0xFF111111),
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final line in document.lines)
                    if (line.divider)
                      Container(
                        height: 1,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        color: const Color(0xFFBBBBBB),
                      )
                    else
                      Text(
                        line.text,
                        textAlign: switch (line.align) {
                          ReceiptAlign.center => TextAlign.center,
                          ReceiptAlign.left => TextAlign.left,
                          ReceiptAlign.right => TextAlign.right,
                        },
                        style: T.tiny.copyWith(
                          color: const Color(0xFF1A1A1A),
                          fontSize: 10.5,
                          height: 1.6,
                          fontWeight: line.bold ? FontWeight.w700 : FontWeight.w400,
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(title, style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
      ],
    );
  }
}
