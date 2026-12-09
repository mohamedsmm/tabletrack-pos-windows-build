import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/arabic_date.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../orders/domain/models.dart';
import '../../reports/domain/models.dart';
import '../../reports/ui/reports_view.dart' show paymentLabel;
import '../domain/models.dart';

/// The dashboard: the day's four figures, today's orders, the month's sales and
/// the three lists that explain them. Every colour comes from the palette, so
/// the screen follows the light and dark themes with no colours of its own.
class DashboardView extends StatelessWidget {
  const DashboardView({
    super.key,
    required this.data,
    required this.search,
    required this.onSearch,
    required this.onRefresh,
    this.loading = false,
    this.error,
  });

  final DashboardData data;
  final String search;
  final ValueChanged<String> onSearch;
  final VoidCallback onRefresh;
  final bool loading;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(context, p),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Flexible(
                  child: Text(error!, style: T.small.copyWith(color: p.bad)),
                ),
                const SizedBox(width: 10),
                SoftButton(
                  label: 'تحديث',
                  icon: Icons.refresh,
                  height: 34,
                  fontSize: 12,
                  onTap: onRefresh,
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        if (loading)
          const Expanded(
            child: Center(
              child: SizedBox(
                width: 140,
                child: LinearProgressIndicator(minHeight: 3),
              ),
            ),
          )
        else ...[
          _kpis(p),
          const SizedBox(height: 10),
          Expanded(
            flex: 53,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 5, child: _todayOrders(p)),
                const SizedBox(width: 10),
                Expanded(flex: 6, child: _monthSales(p)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            flex: 46,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _paymentMethods(p)),
                const SizedBox(width: 10),
                Expanded(child: _topItems(p)),
                const SizedBox(width: 10),
                Expanded(child: _topTables(p)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _header(BuildContext context, Palette p) {
    final now = data.now;
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('لوحة التحكم', style: T.h1.copyWith(color: p.t1)),
            const SizedBox(height: 2),
            Text(
              '${ArabicDate.weekday(now)} ${now.day} ${ArabicDate.month(now)} ${now.year}'
              ' · ${ArabicDate.clockMeridiem(now)}',
              style: T.small.copyWith(color: p.t4),
            ),
          ],
        ),
        const Spacer(),
        SizedBox(
          width: 420,
          child: SearchBox(
            hint: 'بحث سريع في طلبات اليوم...',
            height: 44,
            onChanged: onSearch,
          ),
        ),
      ],
    );
  }

  // ---- The four figures -----------------------------------------------------

  Widget _kpis(Palette p) {
    final yesterday = data.today.previous;
    // IntrinsicHeight, so the four cards share one height without the row
    // taking the whole page: a stretching row in a Column has no height of its
    // own to stretch to and would eat the space the lists below need.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _KpiCard(
              label: 'طلبات اليوم',
              value: '${data.todayOrders}',
              icon: Icons.receipt_long_outlined,
              note: yesterday.orders > 0 ? 'أمس ${yesterday.orders} طلب' : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _KpiCard(
              label: 'إيرادات اليوم',
              value: data.todayRevenue.format(),
              suffix: 'ج.م',
              icon: Icons.point_of_sale_outlined,
              note: yesterday.netSales.minor > 0
                  ? 'أمس ${yesterday.netSales.format()} ج.م'
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _KpiCard(
              label: 'عملاء اليوم',
              value: '${data.todayCustomers}',
              icon: Icons.person_outline,
              note: null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _KpiCard(
              label: 'متوسط الإيراد اليومي',
              value: data.averageDailyRevenue.format(),
              suffix: 'ج.م',
              icon: Icons.insights_outlined,
              note: '${data.now.day} يوم من الشهر',
            ),
          ),
        ],
      ),
    );
  }

  // ---- Today's orders -------------------------------------------------------

  List<PosOrder> _visibleOrders() {
    final term = search.trim().toLowerCase();
    if (term.isEmpty) return data.orders;
    return [
      for (final order in data.orders)
        if ([
          order.orderNumber,
          order.displayNumber,
          order.tableName ?? '',
          order.customerName ?? '',
          order.customerPhone ?? '',
          order.orderTypeLabel,
          order.statusLabel,
        ].any((field) => field.toLowerCase().contains(term)))
          order,
    ];
  }

  Widget _todayOrders(Palette p) {
    final orders = _visibleOrders();
    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SectionLabel('طلبات اليوم'),
              const Spacer(),
              Text(
                '${data.todayOrders} إجمالًا',
                style: T.tiny.copyWith(color: p.t5, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: orders.isEmpty
                ? EmptyState(
                    message: search.trim().isEmpty
                        ? 'لا طلبات اليوم بعد.'
                        : 'لا طلب يطابق البحث.',
                    icon: Icons.receipt_long_outlined,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 6),
                    itemCount: orders.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) =>
                        _OrderRow(order: orders[index], rank: index + 1),
                  ),
          ),
        ],
      ),
    );
  }

  // ---- This month's sales ---------------------------------------------------

  Widget _monthSales(Palette p) {
    final month = ArabicDate.month(data.now);
    final sellingDays = data.sellingDays;
    final caption = sellingDays == 0
        ? 'لا مبيعات مسجّلة في $month بعد.'
        : '$month ${data.now.year} · $sellingDays ${sellingDays == 1 ? 'يوم' : 'أيام'} من ${data.now.day}';
    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionLabel('مبيعات الشهر'),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              MoneyText(
                data.month.kpis.netSales,
                style: T.moneyBig.copyWith(fontSize: 26, color: p.t1),
              ),
              const SizedBox(width: 5),
              Text('ج.م', style: T.tiny.copyWith(color: p.t4)),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(child: _MonthChart(points: data.month.points)),
          const SizedBox(height: 6),
          Text(caption, style: T.tiny.copyWith(color: p.t5, fontSize: 11)),
        ],
      ),
    );
  }

  // ---- Payment methods ------------------------------------------------------

  Widget _paymentMethods(Palette p) {
    final rows = data.today.paymentMethods;
    final total = rows.fold<int>(0, (sum, row) => sum + row.amount.minor);
    final single = rows.length == 1
        ? paymentLabel(rows.first.label).trim()
        : '';
    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionLabel('طريقة الدفع (اليوم)'),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              MoneyText(
                data.todayRevenue,
                style: T.moneyBig.copyWith(fontSize: 26, color: p.t1),
              ),
              const SizedBox(width: 5),
              Text('ج.م', style: T.tiny.copyWith(color: p.t4)),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: rows.isEmpty
                ? const EmptyState(
                    message: 'لا مدفوعات اليوم بعد.',
                    icon: Icons.payments_outlined,
                  )
                : ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      for (final row in rows)
                        _PaymentRow(row: row, total: total),
                    ],
                  ),
          ),
          if (single.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'كل إيرادات اليوم $single',
                style: T.tiny.copyWith(color: p.t5, fontSize: 11),
              ),
            ),
        ],
      ),
    );
  }

  // ---- Top items and tables -------------------------------------------------

  Widget _topItems(Palette p) {
    final items = data.today.topItems.take(5).toList();
    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionLabel('الأصناف الأكثر مبيعًا (اليوم)'),
          const SizedBox(height: 10),
          Expanded(
            child: items.isEmpty
                ? const EmptyState(
                    message: 'لا مبيعات اليوم بعد.',
                    icon: Icons.local_cafe_outlined,
                  )
                : ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return _RankRow(
                        rank: index + 1,
                        title: item.name.trim().isEmpty
                            ? 'صنف بدون اسم'
                            : item.name,
                        subtitle: '${item.quantity} قطعة',
                        trailing: MoneyText(
                          item.sales,
                          style: T.small.copyWith(color: p.t1, fontSize: 12.5),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _topTables(Palette p) {
    final tables = data.topTables;
    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionLabel('الطاولات الأكثر مبيعًا (اليوم)'),
          const SizedBox(height: 10),
          Expanded(
            child: tables.isEmpty
                ? const EmptyState(
                    message: 'لا طلبات على طاولات اليوم.',
                    icon: Icons.table_restaurant_outlined,
                  )
                : ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: tables.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final table = tables[index];
                      return _RankRow(
                        rank: index + 1,
                        title: table.name,
                        subtitle:
                            '${table.orders} ${table.orders == 1 ? 'طلب' : 'طلبات'}',
                        trailing: MoneyText(
                          table.sales,
                          style: T.small.copyWith(color: p.t1, fontSize: 12.5),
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

// ---- Small parts ------------------------------------------------------------

/// One figure: label and icon on top, the number, and the line under it that
/// says what there is to compare it with.
class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    this.suffix,
    this.note,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? suffix;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final accent = BrandAccent.of(context).accent;
    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T.small.copyWith(color: p.t4),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 18, color: accent),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Num(
                  value,
                  style: T.moneyBig.copyWith(fontSize: 26, color: p.t1),
                ),
              ),
              if (suffix != null)
                Padding(
                  padding: const EdgeInsets.only(right: 5),
                  child: Text(suffix!, style: T.tiny.copyWith(color: p.t4)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            note ?? 'لا توجد بيانات للمقارنة',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: T.tiny.copyWith(color: p.t5, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

/// One order of the day: its number, what it holds, when and where, then the
/// amount and the status the cashier reads.
class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order, required this.rank});

  final PosOrder order;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final accent = BrandAccent.of(context).accent;
    final where = (order.tableName ?? '').trim();
    final when = order.createdAt;
    final line = [
      'أوردر #${order.displayNumber}',
      order.orderTypeLabel,
      if (order.itemsCount > 0)
        '${order.itemsCount} ${order.itemsCount == 1 ? 'صنف' : 'أصناف'}',
    ].join(' · ');
    final sub = [
      if (when != null) ArabicDate.clock(when),
      if (where.isNotEmpty) where,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Num(
              '$rank',
              style: T.tiny.copyWith(
                color: accent,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T.small.copyWith(color: p.t2, fontSize: 12.5),
                ),
                if (sub.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.tiny.copyWith(color: p.t5, fontSize: 11),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              MoneyText(
                order.total,
                style: T.small.copyWith(color: p.t1, fontSize: 12.5),
              ),
              const SizedBox(height: 3),
              StatusPill(
                label: order.statusLabel,
                tone: _orderTone(order),
                height: 20,
                fontSize: 10.5,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // The same reading the orders screen uses: cancelled is bad, waiting to be
  // accepted is new, in the kitchen is in progress, ready is good.
  static PillTone _orderTone(PosOrder order) {
    final status = order.serviceStatus.toLowerCase();
    if (status == 'cancelled' || status == 'canceled') return PillTone.bad;
    return switch (order.serviceStep) {
      0 => PillTone.info,
      1 || 2 => PillTone.accent,
      3 => PillTone.good,
      _ => PillTone.neutral,
    };
  }
}

/// A ranked list row: the place, what it is, and what it made.
class _RankRow extends StatelessWidget {
  const _RankRow({
    required this.rank,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final int rank;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final accent = BrandAccent.of(context).accent;
    final first = rank == 1;
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: first ? accent : p.w06,
            shape: BoxShape.circle,
          ),
          child: Num(
            '$rank',
            style: T.tiny.copyWith(
              color: first ? inkOnAccent(accent) : p.t4,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: T.small.copyWith(color: p.t2, fontSize: 12.5),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T.tiny.copyWith(color: p.t5, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        trailing,
      ],
    );
  }
}

/// One payment method with its share of the day's takings.
class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.row, required this.total});

  final BreakdownRow row;
  final int total;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final accent = BrandAccent.of(context).accent;
    final share = row.share > 0
        ? row.share
        : (total == 0 ? 0 : (row.amount.minor * 100 / total).round());
    final label = paymentLabel(row.label).trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.payments_outlined, size: 15, color: p.t4),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label.isEmpty ? 'غير محدد' : label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T.small.copyWith(color: p.t2, fontSize: 12.5),
                ),
              ),
              MoneyText(
                row.amount,
                style: T.small.copyWith(color: p.t1, fontSize: 12.5),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 34,
                child: Num(
                  '$share%',
                  style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Container(
              height: 6,
              color: p.w06,
              child: Row(
                children: [
                  if (share > 0)
                    Expanded(
                      flex: share.clamp(1, 100),
                      child: Container(color: accent),
                    ),
                  if (share < 100)
                    Expanded(
                      flex: (100 - share).clamp(1, 100),
                      child: const SizedBox(),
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

/// The month as one bar a day, with the money scale down the leading edge.
class _MonthChart extends StatelessWidget {
  const _MonthChart({required this.points});

  final List<ChartPoint> points;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final accent = BrandAccent.of(context).accent;
    if (points.isEmpty) {
      return const EmptyState(
        message: 'لا مبيعات هذا الشهر بعد.',
        icon: Icons.show_chart,
      );
    }
    final peak = points.map((point) => point.sales.minor).reduce(math.max);
    final top = _axisTop(peak);
    final busiest = points.reduce(
      (a, b) => a.sales.minor >= b.sales.minor ? a : b,
    );
    // A month is 28-31 bars; the axis names about six of them.
    final every = (points.length / 6).ceil().clamp(1, 31);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 44,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final value in [top, top * 2 ~/ 3, top ~/ 3, 0])
                      Text(
                        _thousands(value ~/ 100),
                        style: T.tiny.copyWith(color: p.t5, fontSize: 10),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (var i = 0; i < 4; i++)
                            Container(height: 1, color: p.w06),
                        ],
                      ),
                    ),
                    Positioned.fill(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final point in points)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 1.5,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    if (identical(point, busiest) &&
                                        peak > 0) ...[
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          point.sales.format(),
                                          style: T.tiny.copyWith(
                                            color: accent,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                    ],
                                    Flexible(
                                      child: FractionallySizedBox(
                                        alignment: Alignment.bottomCenter,
                                        heightFactor: top == 0
                                            ? 0
                                            : (point.sales.minor / top).clamp(
                                                0.0,
                                                1.0,
                                              ),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color:
                                                identical(point, busiest) &&
                                                    peak > 0
                                                ? accent
                                                : accent.withValues(
                                                    alpha: 0.28,
                                                  ),
                                            borderRadius:
                                                const BorderRadius.vertical(
                                                  top: Radius.circular(4),
                                                ),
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
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const SizedBox(width: 44),
            Expanded(
              child: Row(
                children: [
                  for (var i = 0; i < points.length; i++)
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          i % every == 0 ? _dayOf(points[i].label) : '',
                          style: T.tiny.copyWith(color: p.t5, fontSize: 10),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// The day number inside whatever label the server sends ("10", "10 ديسمبر").
  static String _dayOf(String label) {
    final digits = label.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.isEmpty ? label : digits;
  }

  /// A round top for the scale: the smallest of these steps whose three
  /// intervals clear the busiest day.
  static int _axisTop(int peakMinor) {
    if (peakMinor <= 0) return 100;
    const steps = [
      1000,
      2000,
      5000,
      10000,
      20000,
      50000,
      100000,
      200000,
      500000,
      1000000,
      2000000,
      5000000,
      10000000,
      50000000,
      100000000,
    ];
    for (final step in steps) {
      if (step * 3 >= peakMinor) return step * 3;
    }
    return steps.last * 3;
  }

  static String _thousands(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer(value < 0 ? '-' : '');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

/// The ink that reads on an accent fill, decided from the accent itself so a
/// dark brand colour does not get near-black text on it.
Color inkOnAccent(Color accent) =>
    ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
    ? Colors.white
    : const Color(0xFF0A0A0B);
