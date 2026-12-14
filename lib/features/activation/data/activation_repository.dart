import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/json.dart';
import '../domain/pairing.dart';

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

  /// `POST /multi-pos/pair-requests` is public: the till has no token yet, so the request uuid
  /// and the pair secret are the credential until the owner approves.
  Future<PairRequest> createPairRequest({
    required String serverUrl,
    required String fingerprint,
    String? hostname,
    String? os,
  }) async {
    _api.baseUrl = serverUrl;
    final data = await _api.post(
      '/multi-pos/pair-requests',
      body: {
        'device_fingerprint': fingerprint,
        if (hostname != null) 'hostname': hostname,
        if (os != null) 'os': os,
      },
      withUser: false,
    );

    return PairRequest.fromJson(asMap(data));
  }

  /// Polled every two seconds while the QR is on screen.
  Future<PairStatus> pairStatus({
    required String uuid,
    required String secret,
  }) async {
    final data = await _api.get(
      '/multi-pos/pair-requests/$uuid',
      withUser: false,
      headers: {'X-Pair-Secret': secret},
    );

    return PairStatus.fromJson(asMap(data));
  }

  /// `POST /multi-pos/join-requests` is public: the branch code is the only thing the cashier
  /// needs to type, and the owner approves the device from the app.
  Future<PairRequest> createJoinRequest({
    required String serverUrl,
    required String branchCode,
    required String fingerprint,
    String? hostname,
    String? os,
  }) async {
    _api.baseUrl = serverUrl;
    final data = await _api.post(
      '/multi-pos/join-requests',
      body: {
        'branch_code': branchCode,
        'device_fingerprint': fingerprint,
        if (hostname != null) 'hostname': hostname,
        if (os != null) 'os': os,
      },
      withUser: false,
    );

    return PairRequest.fromJson(asMap(data));
  }

  Future<PairStatus> joinStatus({
    required String uuid,
    required String secret,
  }) async {
    final data = await _api.get(
      '/multi-pos/join-requests/$uuid',
      withUser: false,
      headers: {'X-Join-Secret': secret},
    );

    return PairStatus.fromJson(asMap(data));
  }
}
