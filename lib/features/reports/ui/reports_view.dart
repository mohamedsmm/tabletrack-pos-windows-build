import 'package:flutter/material.dart';

import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/models.dart';

class ReportsView extends StatelessWidget {
  const ReportsView({
    super.key,
    required this.report,
    required this.period,
    required this.onPeriod,
    this.shifts,
    required this.onRefresh,
    this.loading = false,
    this.error,
  });

  final SalesReport report;
  final ReportPeriod period;
  final ValueChanged<String> onPeriod;
  final Widget? shifts;
  final VoidCallback onRefresh;
  final bool loading;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final kpis = report.kpis;
    final previous = report.previous;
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
                  Text('التقارير', style: T.h1.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text(
                    '${report.branchLabel} · ${report.periodLabel}',
                    style: T.small.copyWith(color: p.t4),
                  ),
                ],
              ),
              const Spacer(),
              for (final entry in const [
                ('today', 'اليوم'),
                ('yesterday', 'أمس'),
                ('week', 'آخر 7 أيام'),
              ])
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: SoftButton(
                    label: entry.$2,
                    height: 38,
                    fontSize: 13,
                    active: period.value == entry.$1,
                    onTap: () => onPeriod(entry.$1),
                  ),
                ),
              const SizedBox(width: 6),
              SoftButton(
                label: 'تحديث',
                icon: Icons.refresh,
                height: 38,
                fontSize: 13,
                onTap: onRefresh,
              ),
            ],
          ),
          if (shifts != null) ...[
            const SizedBox(height: 10),
            shifts!,
          ],
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(error!, style: T.small.copyWith(color: p.bad)),
            ),
          const SizedBox(height: 12),
          if (loading)
            const LinearProgressIndicator(minHeight: 2)
          else
            const SizedBox(height: 2),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'صافي المبيعات',
                  value: kpis.netSales.format(),
                  suffix: 'ج.م',
                  delta: _delta(kpis.netSales, previous.netSales),
                  deltaPositive: kpis.netSales >= previous.netSales,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  label: 'عدد الطلبات',
                  value: '${kpis.orders}',
                  suffix: 'طلب',
                  delta: _countDelta(kpis.orders, previous.orders),
                  deltaPositive: kpis.orders >= previous.orders,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  label: 'متوسط قيمة الطلب',
                  value: kpis.averageOrder.format(),
                  suffix: 'ج.م',
                  delta: _delta(kpis.averageOrder, previous.averageOrder),
                  deltaPositive: kpis.averageOrder >= previous.averageOrder,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  label: 'المرتجعات',
                  value: kpis.refunds.format(),
                  suffix: 'ج.م',
                  delta: _delta(kpis.refunds, previous.refunds),
                  deltaPositive: kpis.refunds <= previous.refunds,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 340,
                  child: Column(
                    children: [
                      Expanded(
                        child: _BreakdownCard(
                          title: 'طرق الدفع',
                          rows: report.paymentMethods,
                          labels: _paymentLabels,
                          emptyLabel: 'غير محدد',
                          // These are the amounts the server recorded as paid,
                          // not the day's sales, so the title says so.
                          note: 'المحصّل',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: _BreakdownCard(
                          title: 'أنواع الطلبات',
                          rows: report.orderTypes,
                          labels: _orderTypeLabels,
                          emptyLabel: 'بدون نوع',
                        ),
                      ),
                      if (report.branches.length > 1) ...[
                        const SizedBox(height: 10),
                        Expanded(
                          child: _BreakdownCard(
                            title: 'كل الفروع',
                            rows: report.branches,
                            labels: const {},
                            emptyLabel: 'فرع بدون اسم',
                            note: 'الإجمالي ${report.branchesNet.format()} ج.م',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        flex: 3,
                        child: _ChartCard(points: report.points),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        flex: 2,
                        child: _TopItemsCard(items: report.topItems),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _delta(Money current, Money previous) {
    // A baseline under one pound, or one so small that the change runs past
    // 500%, says nothing about the business: it reads as no comparison rather
    // than a four-digit percentage.
    if (previous.minor < 100) return '—';
    final change = report.percentChange(current, previous);
    if (change.abs() > 500) return '—';
    return '${change >= 0 ? '+' : ''}$change%';
  }

  String _countDelta(int current, int previous) {
    if (previous < 1) return '—';
    final change = report.countChange(current, previous);
    if (change.abs() > 500) return '—';
    return '${change >= 0 ? '+' : ''}$change%';
  }
}

/// The server labels a payment method or an order type with its slug; the
/// screen shows the word the cashier uses. An unknown slug keeps its own text
/// rather than being guessed at.
const _paymentLabels = <String, String>{
  'cash': 'كاش',
  'card': 'بطاقة',
  'credit_card': 'بطاقة',
  'debit_card': 'بطاقة',
  'wallet': 'محفظة',
  'instapay': 'إنستاباي',
  'vodafone_cash': 'فودافون كاش',
  'online': 'أونلاين',
  'other': 'أخرى',
};

const _orderTypeLabels = <String, String>{
  'dine_in': 'صالة',
  'table': 'صالة',
  'take_away': 'تيك أواي',
  'takeaway': 'تيك أواي',
  'pickup': 'استلام',
  'delivery': 'توصيل',
  'online': 'أونلاين',
  'other': 'أخرى',
};

String _humanLabel(String raw, Map<String, String> labels) {
  final key = raw.trim().toLowerCase().replaceAll(' ', '_');
  return labels[key] ?? raw;
}

/// A share of zero means the server counted nothing, not "0% of the sales".
String _shareText(int share) => share == 0 ? '—' : '$share%';

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({
    required this.title,
    required this.rows,
    required this.labels,
    required this.emptyLabel,
    this.note,
  });

  final String title;
  final List<BreakdownRow> rows;
  final Map<String, String> labels;

  /// What to call a row the server sent without a name: an empty label is not
  /// a name, and a row that holds money always gets one.
  final String emptyLabel;
  final String? note;

  /// The server's own share when it sends one, otherwise the row's part of the
  /// section total. A row with money never shows an empty percentage; only a
  /// zero amount does.
  int? _shareOf(BreakdownRow row, int total) {
    if (row.amount.minor == 0 || total == 0) return null;
    if (row.share > 0) return row.share;
    return (row.amount.minor * 100 / total).round();
  }

  String _rowLabel(BreakdownRow row) {
    final label = _humanLabel(row.label, labels);
    return label.trim().isEmpty ? emptyLabel : label;
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final colors = [
      const Color(0xFF3B82F6),
      Palette.accent,
      const Color(0xFF10B981),
    ];
    final total = rows.fold<int>(0, (sum, row) => sum + row.amount.minor);
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SectionLabel(title),
              if (note != null) ...[
                const SizedBox(width: 6),
                Text(
                  note!,
                  style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          if (rows.isEmpty)
            Expanded(
              child: EmptyState(message: 'لا بيانات.', icon: Icons.bar_chart),
            )
          else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Row(
                children: [
                  for (var i = 0; i < rows.length; i++)
                    if (_shareOf(rows[i], total) != null)
                      Expanded(
                        flex: _shareOf(rows[i], total)!.clamp(1, 100),
                        child: Container(
                          height: 10,
                          margin: const EdgeInsets.only(left: 2),
                          color: colors[i % colors.length],
                        ),
                      ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < rows.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: colors[i % colors.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _rowLabel(rows[i]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: T.small.copyWith(color: p.t2, fontSize: 12.5),
                      ),
                    ),
                    MoneyText(
                      rows[i].amount,
                      style: T.small.copyWith(color: p.t3, fontSize: 12.5),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 34,
                      child: Num(
                        _shareOf(rows[i], total) == null
                            ? '—'
                            : '${_shareOf(rows[i], total)}%',
                        style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.points});

  final List<ChartPoint> points;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final maxMinor = points.isEmpty
        ? 1
        : points
              .map((point) => point.sales.minor)
              .reduce((a, b) => a > b ? a : b);
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SectionLabel('المبيعات حسب الساعات'),
              const Spacer(),
              StatusPill(label: 'اليوم', tone: PillTone.neutral),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: points.isEmpty
                ? const EmptyState(
                    message: 'لا مبيعات في هذه الفترة.',
                    icon: Icons.show_chart,
                  )
                : points.length == 1
                ? _singlePoint(p, points.first)
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final point in points)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Flexible(
                                  child: FractionallySizedBox(
                                    heightFactor: maxMinor == 0
                                        ? 0.02
                                        : (point.sales.minor / maxMinor).clamp(
                                            0.02,
                                            1,
                                          ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: point.sales.minor == maxMinor
                                            ? Palette.accent
                                            : Palette.accent.withValues(
                                                alpha: 0.28,
                                              ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                SizedBox(
                                  height: 16,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      point.label,
                                      style: T.tiny.copyWith(
                                        color: p.t4,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// A period with one bucket has no shape to draw, so it is a dot on a rule
  /// instead of a bar that fills the card and implies volume.
  Widget _singlePoint(Palette p, ChartPoint point) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 2,
                    color: Palette.accent.withValues(alpha: 0.22),
                  ),
                ),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Palette.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 2,
                    color: Palette.accent.withValues(alpha: 0.22),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 16,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              point.label,
              style: T.tiny.copyWith(color: p.t4, fontSize: 11),
            ),
          ),
        ),
      ],
    );
  }
}

class _TopItemsCard extends StatelessWidget {
  const _TopItemsCard({required this.items});

  final List<TopItem> items;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionLabel('الأصناف الأكثر مبيعًا'),
          const SizedBox(height: 8),
          Row(
            children: [
              SizedBox(
                width: 24,
                child: Text('#', style: T.tiny.copyWith(color: p.t5)),
              ),
              Expanded(
                child: Text('الصنف', style: T.tiny.copyWith(color: p.t5)),
              ),
              SizedBox(
                width: 46,
                child: Text(
                  'الكمية',
                  textAlign: TextAlign.end,
                  style: T.tiny.copyWith(color: p.t5),
                ),
              ),
              SizedBox(
                width: 46,
                child: Text(
                  'النسبة',
                  textAlign: TextAlign.end,
                  style: T.tiny.copyWith(color: p.t5),
                ),
              ),
              SizedBox(
                width: 112,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 14),
                  child: Text(
                    'المبيعات',
                    textAlign: TextAlign.end,
                    style: T.tiny.copyWith(color: p.t5),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Expanded(
            child: items.isEmpty
                ? const EmptyState(message: 'لا بيانات.', icon: Icons.list_alt)
                : ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 24,
                              child: Text(
                                '${index + 1}',
                                style: T.tiny.copyWith(color: p.t4),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: T.small.copyWith(
                                  color: p.t2,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 46,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Num(
                                    '${item.quantity}',
                                    style: T.tiny.copyWith(color: p.t3),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 46,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Num(
                                    _shareText(item.share),
                                    style: T.tiny.copyWith(color: p.t4),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 112,
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 14,
                                ),
                                child: MoneyText(
                                  item.sales,
                                  style: T.tiny.copyWith(
                                    color: p.t2,
                                    fontSize: 12,
                                  ),
                                ),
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
    );
  }
}

class ReportPeriod {
  const ReportPeriod(this.value, this.label);

  final String value;
  final String label;
}
