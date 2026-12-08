import '../../../core/api/api_client.dart';
import '../../../core/json.dart';
import '../domain/package_models.dart';

/// Reads the two routes the packages screen needs and resolves them into one
/// model. The screen never talks to the API itself.
class PackagesRepository {
  PackagesRepository(this._api);

  final ApiClient _api;

  Future<PackagesModel> load() async {
    final packages = await _api.get('/pos/packages', withMachine: true);
    final license = await _api.get('/platform/license', withMachine: true);
    return PackagesModel.fromServer(
      packages: asMap(packages),
      license: asMap(license),
    );
  }
}
