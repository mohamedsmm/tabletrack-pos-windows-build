import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/json.dart';

class ActivationResult {
  const ActivationResult({
    required this.machineToken,
    required this.publicId,
    required this.restaurantId,
    required this.restaurantName,
    required this.branchName,
  });

  final String machineToken;
  final String publicId;
  final int restaurantId;
  final String restaurantName;
  final String branchName;
}

class ActivationRepository {
  ActivationRepository(this._api);

  final ApiClient _api;

  /// `POST /multi-pos/activate` needs no token: the code is the credential.
  Future<ActivationResult> activate({
    required String serverUrl,
    required String code,
    required String deviceId,
    required String alias,
  }) async {
    _api.baseUrl = serverUrl;
    final data = await _api.post(
      '/multi-pos/activate',
      body: {'code': code, 'device_id': deviceId, 'alias': alias},
      withUser: false,
    );
    final json = asMap(data);
    final token = asString(pick(json, ['token', 'machine_token', 'pos_machine_token']));
    final publicId = asString(pick(json, ['public_id', 'machine_public_id']));
    if (token == null || publicId == null) {
      throw ApiException(
        failure: ApiFailure.validation,
        message: 'رد التفعيل غير مكتمل. تأكد من عنوان السيرفر.',
      );
    }
    return ActivationResult(
      machineToken: token,
      publicId: publicId,
      restaurantId: asInt(pick(json, ['restaurant_id'])) ?? 0,
      restaurantName: asString(pick(json, ['restaurant_name'])) ?? '',
      branchName: asString(pick(json, ['branch_name'])) ?? '',
    );
  }

  /// Used by the Devices screen: does this device still have a valid machine?
  Future<bool> check(String machineToken) async {
    final data = await _api.get(
      '/multi-pos/check',
      query: {'pos_machine_token': machineToken},
      withUser: false,
    );
    return asBool(asMap(data)['active'], fallback: true);
  }
}
