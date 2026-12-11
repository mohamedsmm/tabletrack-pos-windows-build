import '../../../core/api/api_client.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

class ReportsRepository {
  ReportsRepository(this._api);

  final ApiClient _api;

  Future<SalesReport> sales({
    String period = 'today',
    DateTime? from,
    DateTime? to,
    int top = 10,
    int? operationalShiftId,
  }) async {
    final data = await _api.get('/pos/reports/sales', query: {
      'period': period,
      if (operationalShiftId != null) 'operational_shift_id': operationalShiftId,
      if (from != null) 'from': _date(from),
      if (to != null) 'to': _date(to),
      'top': top,
    });
    return SalesReport.fromJson(asMap(data));
  }

  String _date(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}
