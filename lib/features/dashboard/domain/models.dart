import '../../../core/money.dart';
import '../../orders/domain/models.dart';
import '../../reports/domain/models.dart';

/// One table's share of the day, counted from the orders the dashboard already
/// holds. Takeaway and delivery orders carry no table, so they are not here.
class TableSale {
  const TableSale({
    required this.name,
    required this.orders,
    required this.sales,
  });

  final String name;
  final int orders;
  final Money sales;
}

/// What the dashboard draws: the sales report for today, the same report for the
/// month so far, and today's orders. Every figure comes from those three reads,
/// so the screen adds no number of its own except the ones it counts from the
/// order rows it was given.
class DashboardData {
  const DashboardData({
    required this.today,
    required this.month,
    required this.orders,
    required this.now,
  });

  final SalesReport today;
  final SalesReport month;

  /// Today's orders, newest first.
  final List<PosOrder> orders;
  final DateTime now;

  factory DashboardData.empty(DateTime now) => DashboardData(
    today: SalesReport.empty,
    month: SalesReport.empty,
    orders: const [],
    now: now,
  );

  Money get todayRevenue => today.kpis.netSales;

  int get todayOrders => today.kpis.orders;

  /// The customers today's orders name. A walk-in order carries no customer, so
  /// it is not counted as one.
  int get todayCustomers {
    final keys = <String>{};
    for (final order in orders) {
      if (_isCanceled(order)) continue;
      final phone = (order.customerPhone ?? '').trim();
      final key = phone.isNotEmpty ? phone : (order.customerName ?? '').trim();
      if (key.isNotEmpty) keys.add(key);
    }
    return keys.length;
  }

  /// The month's sales over the days that have passed, the way the web
  /// dashboard divides them: the total so far over the day of the month.
  Money get averageDailyRevenue {
    if (now.day <= 0) return Money.zero;
    return Money((month.kpis.netSales.minor / now.day).round());
  }

  /// The days this month that sold something, for the chart's caption.
  int get sellingDays =>
      month.points.where((point) => point.sales.minor > 0).length;

  /// The day's tables, highest first. A canceled order is not a table's sale.
  List<TableSale> get topTables {
    final totals = <String, TableSale>{};
    for (final order in orders) {
      if (_isCanceled(order)) continue;
      final name = (order.tableName ?? '').trim();
      if (name.isEmpty) continue;
      final row = totals[name];
      totals[name] = TableSale(
        name: name,
        orders: (row?.orders ?? 0) + 1,
        sales: (row?.sales ?? Money.zero) + order.total,
      );
    }
    final rows = totals.values.toList()
      ..sort((a, b) => b.sales.minor.compareTo(a.sales.minor));
    return rows.take(4).toList();
  }

  bool _isCanceled(PosOrder order) {
    const canceled = {'canceled', 'cancelled'};
    return canceled.contains(order.status.toLowerCase()) ||
        canceled.contains(order.serviceStatus.toLowerCase());
  }
}
