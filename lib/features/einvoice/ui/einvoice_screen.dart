import 'package:flutter/material.dart';

import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';

class EInvoiceScreen extends StatelessWidget {
  const EInvoiceScreen({super.key});

  static const _invoices = [
    ('#162', 'توصيل · نهى عادل', '455.50', '13:04', 'بانتظار الإرسال'),
    ('#161', 'توصيل · كريم مجدي', '516.30', '12:59', 'بانتظار الإرسال'),
    ('#158', 'صالة · تراس 20', '131.00', '12:51', 'قيد الإرسال'),
    ('#153', 'استلام · عميل الكشك', '298.00', '12:34', 'مقبول'),
    ('#150', 'توصيل · منصة طلبات', '1,184.60', '12:19', 'مقبول'),
    ('#146', 'صالة · شركة النيل للتجارة', '2,340.00', '11:48', 'مرفوض'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      children: [
        SizedBox(width: 380, child: _detail(p)),
        const SizedBox(width: 12),
        Expanded(child: _list(p)),
      ],
    );
  }

  Widget _detail(Palette p) {
    return Panel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('إيصال #146', style: T.h1.copyWith(color: p.t1)),
              const Spacer(),
              const StatusPill(label: 'مرفوض', tone: PillTone.bad, dot: true),
            ],
          ),
          Text('صالة · شركة النيل للتجارة', style: T.small.copyWith(color: p.t4)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.bad.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('سبب الرفض', style: T.label.copyWith(color: p.bad)),
                const SizedBox(height: 4),
                Text('رقم التسجيل الضريبي للمشتري غير صحيح. الفواتير باسم شركة تحتاج رقمًا مكوّنًا من 9 أرقام.',
                    style: T.small.copyWith(color: p.bad, height: 1.7, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          CardBox(
            child: Column(
              children: [
                _row(p, 'المبلغ', '2,340.00 ج.م'),
                _row(p, 'ضريبة القيمة المضافة', '287.37 ج.م'),
                _row(p, 'الرقم الموحد', '—'),
                _row(p, 'رقم جهاز الكاشير', 'POS-01-7F3A'),
                _row(p, 'المحاولات', '1'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PrimaryButton(label: 'تصحيح بيانات العميل وإعادة الإرسال', height: 52, expand: true, onTap: () {}),
          const SizedBox(height: 8),
          GhostButton(label: 'عرض الإيصال المطبوع', height: 48, expand: true, onTap: () {}),
          const Spacer(),
          CardBox(
            child: Column(
              children: [
                _row(p, 'الحالة', 'مربوط', valueColor: p.good),
                _row(p, 'الرقم الضريبي للمطعم', '512-334-901'),
                _row(p, 'كود النشاط', '5610 · مطاعم'),
                _row(p, 'التوقيع', 'من السيرفر عند الإرسال'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(Palette p, String label, String value, {Color? valueColor}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Text(label, style: T.small.copyWith(color: p.t4, fontSize: 12)),
            const Spacer(),
            Text(value,
                style: T.small.copyWith(color: valueColor ?? p.t2, fontSize: 12)),
          ],
        ),
      );

  Widget _list(Palette p) {
    return Panel(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الإيصال الإلكتروني', style: T.h1.copyWith(color: p.t1)),
                  Text('كل إيصال يُوقف ويرسل لمنظومة مصلحة الضرائب، وما يُصدر بدون إنترنت يُرسل تلقائيًا لاحقًا.',
                      style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
                ],
              ),
              const Spacer(),
              const StatusPill(label: 'قريبًا', tone: PillTone.warn),
              const SizedBox(width: 8),
              PrimaryButton(label: 'إرسال المعلّق الآن (3)', height: 42, onTap: () {}),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final entry in const [
                ('كل إيصالات اليوم', '58'),
                ('مقبولة', '53'),
                ('بانتظار الإرسال', '4'),
                ('مرفوضة', '1'),
              ])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: CardBox(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          Text(entry.$1, style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                          const Spacer(),
                          Num(entry.$2,
                              style: T.label.copyWith(color: p.t1, fontSize: 15)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: CardBox(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(width: 70, child: Text('الإيصال', style: T.tiny.copyWith(color: p.t4))),
                      Expanded(child: Text('النوع والعميل', style: T.tiny.copyWith(color: p.t4))),
                      SizedBox(width: 70, child: Text('الوقت', textAlign: TextAlign.center, style: T.tiny.copyWith(color: p.t4))),
                      SizedBox(width: 90, child: Text('المبلغ', textAlign: TextAlign.center, style: T.tiny.copyWith(color: p.t4))),
                      SizedBox(width: 110, child: Text('الحالة', textAlign: TextAlign.center, style: T.tiny.copyWith(color: p.t4))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: ListView.separated(
                      itemCount: _invoices.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final invoice = _invoices[index];
                        final tone = switch (invoice.$5) {
                          'مقبول' => PillTone.good,
                          'مرفوض' => PillTone.bad,
                          'قيد الإرسال' => PillTone.info,
                          _ => PillTone.warn,
                        };
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 70,
                                child: Text(invoice.$1,
                                    style: T.small.copyWith(color: p.t1, fontSize: 12.5)),
                              ),
                              Expanded(
                                child: Text(invoice.$2,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: T.small.copyWith(color: p.t2, fontSize: 12.5)),
                              ),
                              SizedBox(
                                width: 70,
                                child: Num(invoice.$4,
                                    style: T.tiny.copyWith(color: p.t4)),
                              ),
                              SizedBox(
                                width: 90,
                                child: MoneyText(Money.parse(invoice.$3),
                                    style: T.small.copyWith(color: p.t2, fontSize: 12.5)),
                              ),
                              SizedBox(
                                width: 110,
                                child: Center(
                                  child: StatusPill(label: invoice.$5, tone: tone, fontSize: 10.5),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
