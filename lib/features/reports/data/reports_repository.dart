import '../../../core/api/api_client.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

class ReportsRepository {
  ReportsRepository(this._api);

  final ApiClient _api;

  /// [groupBy] asks for `hour` or `day` buckets. Left null the server picks by
  /// range length; the dashboard asks for days so a month reads as one bar a day.
  Future<SalesReport> sales({
    String period = 'today',
    DateTime? from,
    DateTime? to,
    int top = 10,
    String? groupBy,
  }) async {
    final data = await _api.get('/pos/reports/sales', query: {
      'period': period,
      if (from != null) 'from': _date(from),
      if (to != null) 'to': _date(to),
      'top': top,
      if (groupBy != null) 'group_by': groupBy,
    });
    return SalesReport.fromJson(asMap(data));
  }

  String _date(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}
