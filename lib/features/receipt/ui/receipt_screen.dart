import 'package:flutter/material.dart';

import '../../../core/printing/receipt.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';

/// The three printed papers, rendered from the same `ReceiptDocument` the
/// printer receives, so what is previewed is what comes out.
class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key, this.printerName = 'EPSON TM-T20 · شبكة'});

  final String printerName;

  static ReceiptDocument customerReceipt() => ReceiptDocument(
        title: 'مطعم الشامي',
        lines: [
          const ReceiptLine('فرع المعادي · شارع 9', align: ReceiptAlign.center),
          const ReceiptLine('الرقم الضريبي 901-334-512', align: ReceiptAlign.center),
          const ReceiptLine(''),
          const ReceiptLine('فاتورة ضريبية مبسطة', bold: true, align: ReceiptAlign.center),
          ReceiptLine.dividerLine,
          ReceiptLine(ReceiptDocument.padRow('رقم الطلب', '#148')),
          ReceiptLine(ReceiptDocument.padRow('النوع', 'صالة · طاولة 7')),
          ReceiptLine(ReceiptDocument.padRow('الكاشير', 'يوسف / أحمد')),
          ReceiptLine(ReceiptDocument.padRow('التاريخ', '08/12/2026 13:05')),
          ReceiptLine.dividerLine,
          ReceiptLine(ReceiptDocument.padRow('الصنف', 'ك · المبلغ'), bold: true),
          ReceiptLine(ReceiptDocument.padRow('كفتة مشوية', '2 · 320.00')),
          ReceiptLine(ReceiptDocument.padRow('ريش ضاني', '1 · 390.00')),
          ReceiptLine(ReceiptDocument.padRow('سلطة خضراء', '1 · 45.00')),
          ReceiptLine(ReceiptDocument.padRow('بيبسي', '4 · 100.00')),
          ReceiptLine.dividerLine,
          ReceiptLine(ReceiptDocument.padRow('المجموع', '855.00')),
          ReceiptLine(ReceiptDocument.padRow('خدمة 12%', '102.60')),
          ReceiptLine(ReceiptDocument.padRow('ضريبة 14%', '134.06')),
          ReceiptLine.dividerLine,
          ReceiptLine(ReceiptDocument.padRow('الإجمالي', '1,091.66'), bold: true),
          ReceiptLine(ReceiptDocument.padRow('مدفوع نقدًا', '1,100.00')),
          ReceiptLine(ReceiptDocument.padRow('الباقي', '8.34')),
          const ReceiptLine(''),
          const ReceiptLine('شكرًا لزيارتكم', align: ReceiptAlign.center),
          const ReceiptLine('POS-01 · OFF-0148 · طبع بدون إنترنت',
              align: ReceiptAlign.center),
        ],
      );

  static ReceiptDocument kotTicket() => ReceiptDocument(
        title: 'المطبوعات',
        lines: [
          const ReceiptLine('طاولة 4', bold: true, align: ReceiptAlign.center),
          const ReceiptLine('تذكرة #2 · طلب #151# · الويتر كريم', align: ReceiptAlign.center),
          const ReceiptLine('إضافة على الطلب', align: ReceiptAlign.center),
          ReceiptLine.dividerLine,
          const ReceiptLine('1× ريش ضاني', bold: true, align: ReceiptAlign.center),
          const ReceiptLine('استواء جيد', align: ReceiptAlign.center),
          const ReceiptLine('2× كفتة مشوية', bold: true, align: ReceiptAlign.center),
          const ReceiptLine('سوا زيادة', align: ReceiptAlign.center),
          const ReceiptLine('1× شيش طاووق', bold: true, align: ReceiptAlign.center),
          const ReceiptLine('بدون توم', align: ReceiptAlign.center),
          ReceiptLine.dividerLine,
          const ReceiptLine('13:01:42 · جهاز الكاشير 1', align: ReceiptAlign.center),
        ],
      );

  static ReceiptDocument closingReport() => ReceiptDocument(
        title: 'تقرير إغلاق الوردية',
        lines: [
          const ReceiptLine('وردة #42 · جهاز الكاشير 1', align: ReceiptAlign.center),
          const ReceiptLine('أحمد · 09:12 ← 17:04 · 08/12/2026',
              align: ReceiptAlign.center),
          ReceiptLine.dividerLine,
          const ReceiptLine('المبيعات', bold: true),
          ReceiptLine(ReceiptDocument.padRow('عدد الطلبات', '64')),
          ReceiptLine(ReceiptDocument.padRow('ملغاة', '2 · 330.00')),
          ReceiptLine(ReceiptDocument.padRow('خصومات', '185.00')),
          ReceiptLine(ReceiptDocument.padRow('صافي المبيعات', '17,710.50'), bold: true),
          ReceiptLine.dividerLine,
          const ReceiptLine('طرق الدفع', bold: true),
          ReceiptLine(ReceiptDocument.padRow('نقدي', '8,420.50')),
          ReceiptLine(ReceiptDocument.padRow('بطاقات', '5,310.00')),
          ReceiptLine(ReceiptDocument.padRow('إنستاباي', '1,240.00')),
          ReceiptLine(ReceiptDocument.padRow('منصات التوصيل', '2,180.00')),
          ReceiptLine(ReceiptDocument.padRow('آجل', '540.00')),
          ReceiptLine.dividerLine,
          const ReceiptLine('الدرج', bold: true),
          ReceiptLine(ReceiptDocument.padRow('رصيد البداية', '1,000.00')),
          ReceiptLine(ReceiptDocument.padRow('حركات الدرج', '-2,645.00')),
          ReceiptLine(ReceiptDocument.padRow('مرتجعات', '-120.00')),
          ReceiptLine(ReceiptDocument.padRow('المتوقع', '6,655.50')),
          ReceiptLine(ReceiptDocument.padRow('المعدود', '6,645.50')),
          ReceiptLine(ReceiptDocument.padRow('عجز · فكة ناقصة', '10.00'), bold: true),
          ReceiptLine.dividerLine,
          const ReceiptLine('توقيع الكاشير            توقيع المدير'),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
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
                    document: closingReport(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: _Paper(title: 'تذكرة المطبخ', document: kotTicket())),
                const SizedBox(width: 12),
                Expanded(
                  child: _Paper(title: 'إيصال العميل', document: customerReceipt()),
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
                  color: p.shadow.withValues(alpha: 0.12),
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
