import '../../../core/json.dart';
import '../../../core/money.dart';

class ReportKpis {
  const ReportKpis({
    required this.netSales,
    required this.grossSales,
    required this.refunds,
    required this.tax,
    required this.orders,
    required this.averageOrder,
    required this.canceledOrders,
    required this.canceledValue,
  });

  final Money netSales;
  final Money grossSales;
  final Money refunds;
  final Money tax;
  final int orders;
  final Money averageOrder;
  final int canceledOrders;
  final Money canceledValue;

  static const empty = ReportKpis(
    netSales: Money.zero,
    grossSales: Money.zero,
    refunds: Money.zero,
    tax: Money.zero,
    orders: 0,
    averageOrder: Money.zero,
    canceledOrders: 0,
    canceledValue: Money.zero,
  );

  factory ReportKpis.fromJson(Map<String, dynamic> json) => ReportKpis(
        netSales: asMoney(pick(json, ['net_sales'])),
        grossSales: asMoney(pick(json, ['gross_sales'])),
        refunds: asMoney(pick(json, ['refunds'])),
        tax: asMoney(pick(json, ['tax'])),
        orders: asInt(pick(json, ['orders'])) ?? 0,
        averageOrder: asMoney(pick(json, ['average_order'])),
        canceledOrders: asInt(pick(json, ['canceled_orders'])) ?? 0,
        canceledValue: asMoney(pick(json, ['canceled_value'])),
      );
}

class ChartPoint {
  const ChartPoint({required this.label, required this.sales, required this.orders});

  final String label;
  final Money sales;
  final int orders;

  factory ChartPoint.fromJson(Map<String, dynamic> json) => ChartPoint(
        label: asString(pick(json, ['label'])) ?? '',
        sales: asMoney(pick(json, ['sales'])),
        orders: asInt(pick(json, ['orders'])) ?? 0,
      );
}

class BreakdownRow {
  const BreakdownRow({
    required this.label,
    required this.amount,
    required this.count,
    required this.share,
  });

  final String label;
  final Money amount;
  final int count;
  final int share;

  factory BreakdownRow.fromJson(Map<String, dynamic> json, {String labelKey = 'method'}) =>
      BreakdownRow(
        label: asString(pick(json, [labelKey, 'name', 'label'])) ?? '',
        amount: asMoney(pick(json, ['amount', 'sales'])),
        count: asInt(pick(json, ['payments', 'orders', 'count'])) ?? 0,
        share: asInt(pick(json, ['share_percent', 'share'])) ?? 0,
      );
}

class TopItem {
  const TopItem({
    required this.name,
    required this.quantity,
    required this.sales,
    required this.share,
  });

  final String name;
  final int quantity;
  final Money sales;
  final int share;

  factory TopItem.fromJson(Map<String, dynamic> json) => TopItem(
        name: asString(pick(json, ['name', 'item_name'])) ?? '',
        quantity: asInt(pick(json, ['quantity', 'qty'])) ?? 0,
        sales: asMoney(pick(json, ['sales', 'amount'])),
        share: asInt(pick(json, ['share_percent', 'share'])) ?? 0,
      );
}

class SalesReport {
  const SalesReport({
    required this.kpis,
    required this.previous,
    required this.points,
    required this.paymentMethods,
    required this.orderTypes,
    required this.topItems,
    this.branches = const [],
    this.branchesNet = Money.zero,
    this.groupBy = 'hour',
    this.periodLabel = 'اليوم',
    this.branchLabel = '',
    this.isSample = false,
  });

  final ReportKpis kpis;
  final ReportKpis previous;
  final List<ChartPoint> points;
  final List<BreakdownRow> paymentMethods;
  final List<BreakdownRow> orderTypes;
  final List<TopItem> topItems;

  // Net sales and orders of every branch, sent only to the restaurant admin.
  final List<BreakdownRow> branches;
  final Money branchesNet;
  final String groupBy;
  final String periodLabel;
  final String branchLabel;
  final bool isSample;

  static const empty = SalesReport(
    kpis: ReportKpis.empty,
    previous: ReportKpis.empty,
    points: [],
    paymentMethods: [],
    orderTypes: [],
    topItems: [],
  );

  int percentChange(Money current, Money previous) {
    if (previous.minor == 0) return current.minor == 0 ? 0 : 100;
    return ((current.minor - previous.minor) * 100 / previous.minor).round();
  }

  int countChange(int current, int previous) {
    if (previous == 0) return current == 0 ? 0 : 100;
    return ((current - previous) * 100 / previous).round();
  }

  factory SalesReport.fromJson(Map<String, dynamic> json) {
    final chart = asMap(json['chart']);
    final allBranches = asMap(json['all_branches']);
    return SalesReport(
      kpis: ReportKpis.fromJson(asMap(json['kpis'])),
      previous: ReportKpis.fromJson(asMap(json['previous_kpis'])),
      points: asMapList(chart['points']).map(ChartPoint.fromJson).toList(),
      paymentMethods: asMapList(json['payment_methods']).map(BreakdownRow.fromJson).toList(),
      orderTypes: asMapList(json['order_types'])
          .map((row) => BreakdownRow.fromJson(row, labelKey: 'order_type'))
          .toList(),
      topItems: asMapList(json['top_items']).map(TopItem.fromJson).toList(),
      branches: [
        for (final row in asMapList(allBranches['branches']))
          BreakdownRow(
            label: asString(row['name']) ?? '',
            amount: asMoney(asMap(row['kpis'])['net_sales']),
            count: asInt(asMap(row['kpis'])['orders']) ?? 0,
            share: 0,
          ),
      ],
      branchesNet: asMoney(asMap(allBranches['total'])['net_sales']),
      groupBy: asString(pick(chart, ['group_by'])) ?? 'hour',
    );
  }
}
