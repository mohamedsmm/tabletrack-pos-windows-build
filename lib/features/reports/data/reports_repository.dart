import '../../../core/api/api_client.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

class ReportsRepository {
  ReportsRepository(this._api, [this._cache]);

  final ApiClient _api;
  final KvCache? _cache;

  Future<SalesReport> sales({
    String period = 'today',
    DateTime? from,
    DateTime? to,
    int top = 10,
    int? operationalShiftId,
    bool allBranches = false,
  }) async {
    final query = {
      'period': period,
      if (allBranches) 'all_branches': 1,
      if (operationalShiftId != null) 'operational_shift_id': operationalShiftId,
      if (from != null) 'from': _date(from),
      if (to != null) 'to': _date(to),
      'top': top,
    };
    Future<dynamic> load() => _api.get('/pos/reports/sales', query: query);
    // Offline the report opens on the last figures the server sent for the same filter.
    final data = await (_cache?.fetch('report:${Uri(queryParameters: {for (final e in query.entries) e.key: '${e.value}'}).query}', load) ?? load());
    return SalesReport.fromJson(asMap(data));
  }

  String _date(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}
