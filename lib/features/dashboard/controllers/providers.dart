import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/db/kv_cache.dart';
import '../../orders/data/orders_repository.dart';
import '../../reports/data/reports_repository.dart';
import '../../reports/domain/models.dart';
import '../domain/models.dart';

/// The dashboard's three reads, all on routes the app already calls: the sales
/// report for today, the same report for the month so far (one point per day)
/// and today's orders. No new endpoint and no new query the server does not
/// already answer.
final dashboardProvider = FutureProvider<DashboardData>((ref) async {
  final services = ref.read(servicesProvider);
  final now = DateTime.now();
  final reports = ReportsRepository(services.api);

  final results = await Future.wait<Object>([
    reports.sales(period: 'today'),
    reports.sales(
      period: 'custom',
      from: DateTime(now.year, now.month, 1),
      to: now,
      groupBy: 'day',
    ),
    OrdersRepository(
      services.api,
      KvCache(services.db),
    ).list(from: now, to: now, limit: 50),
  ]);

  return DashboardData(
    today: results[0] as SalesReport,
    month: results[1] as SalesReport,
    orders: (results[2] as OrderPage).orders,
    now: now,
  );
});
