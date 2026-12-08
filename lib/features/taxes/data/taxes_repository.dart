import '../../../core/api/api_client.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

class TaxesRepository {
  TaxesRepository(this._api);

  final ApiClient _api;

  Future<TaxSettings> settings() async =>
      TaxSettings.fromJson(asMap(await _api.get('/pos/tax-settings')));

  Future<void> updateSettings({String? mode, bool? inclusive, bool? chargesInBase}) =>
      _api.put('/pos/tax-settings', body: {
        if (mode != null) 'tax_mode': mode,
        if (inclusive != null) 'tax_inclusive': inclusive,
        if (chargesInBase != null) 'include_charges_in_tax_base': chargesInBase,
      });

  Future<void> save({int? id, required String name, required num percent}) {
    final body = {'tax_name': name, 'tax_percent': percent};
    if (id == null) return _api.post('/pos/taxes', body: body);
    return _api.put('/pos/taxes/$id', body: body);
  }

  Future<void> delete(int id) => _api.delete('/pos/taxes/$id');
}

// SUMMARY
// Server calls for the taxes screen: reads and changes the tax settings, and
// adds, edits and deletes individual taxes.
