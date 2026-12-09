import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../controllers/providers.dart';
import '../domain/models.dart';
import 'dashboard_view.dart';

/// The dashboard page. It reads the day's figures once, keeps the last answer
/// on screen while the next one loads, and filters today's orders by whatever
/// the cashier types in the search box (the list is already in hand, so the
/// search costs no request).
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final report = ref.watch(dashboardProvider);
    return DashboardView(
      data: report.value ?? DashboardData.empty(DateTime.now()),
      search: _search,
      onSearch: (value) => setState(() => _search = value),
      onRefresh: () => ref.invalidate(dashboardProvider),
      loading: report.isLoading && !report.hasValue,
      error: report.hasError ? cashierMessage(report.error) : null,
    );
  }
}
