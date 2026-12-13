import 'package:flutter/material.dart';
import '../../../core/api/api_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/kv_cache.dart';
import '../../../app/providers.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../data/reports_repository.dart';
import '../domain/models.dart';
import '../../orders/ui/operational_shift_chips.dart';
import 'reports_view.dart';


class ReportsController extends Notifier<ReportPeriod> {
  @override
  ReportPeriod build() => const ReportPeriod('today', 'اليوم');

  void set(ReportPeriod period) => state = period;
}

final reportPeriodProvider =
    NotifierProvider<ReportsController, ReportPeriod>(ReportsController.new);

class ReportShiftController extends Notifier<int?> {
  @override
  int? build() => null;

  void set(int? shiftId) => state = shiftId;
}

final reportShiftProvider = NotifierProvider<ReportShiftController, int?>(ReportShiftController.new);

final salesReportProvider = FutureProvider<SalesReport>((ref) async {
  final period = ref.watch(reportPeriodProvider);
  final services = ref.read(servicesProvider);
  final report = await ReportsRepository(services.api, KvCache(services.db)).sales(
    period: period.value,
    operationalShiftId: ref.watch(reportShiftProvider),
    allBranches: ref.read(sessionProvider).isRestaurantAdmin,
  );
  return SalesReport(
    kpis: report.kpis,
    previous: report.previous,
    points: report.points,
    paymentMethods: report.paymentMethods,
    orderTypes: report.orderTypes,
    topItems: report.topItems,
    branches: report.branches,
    branchesNet: report.branchesNet,
    groupBy: report.groupBy,
    periodLabel: period.label,
    branchLabel: services.api.displayHost,
  );
});

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(salesReportProvider);
    final period = ref.watch(reportPeriodProvider);
    return ReportsView(
      report: report.value ?? SalesReport.empty,
      period: period,
      loading: report.isLoading && !report.hasValue,
      error: report.hasError ? cashierMessage(report.error) : null,
      onPeriod: (value) => ref
          .read(reportPeriodProvider.notifier)
          .set(ReportPeriod(value, switch (value) {
            'yesterday' => 'أمس',
            'week' => 'آخر 7 أيام',
            'month' => 'هذا الشهر',
            _ => 'اليوم',
          })),
      onRefresh: () => ref.invalidate(salesReportProvider),
      shifts: OperationalShiftChips(
        selected: ref.watch(reportShiftProvider),
        onPick: ref.read(reportShiftProvider.notifier).set,
      ),
    );
  }
}

