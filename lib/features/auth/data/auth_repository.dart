import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  Future<List<PinUser>> pinUsers() async {
    final data = await _api.get('/auth/pin-users', withUser: false, withMachine: true);
    return asMapList(data).map(PinUser.fromJson).toList();
  }

  Future<SignedInUser> pinLogin({required int userId, required String pin}) async {
    final data = await _api.post(
      '/auth/pin-login',
      body: {'user_id': userId, 'pin': pin},
      withUser: false,
      withMachine: true,
    );
    return SignedInUser.fromResponse(asMap(data));
  }

  Future<SignedInUser> passwordLogin({
    required String email,
    required String password,
  }) async {
    final data = await _api.post(
      '/auth/login',
      body: {'email': email, 'password': password},
      withUser: false,
    );
    return SignedInUser.fromResponse(asMap(data));
  }

  /// Optional: a failure here must never keep the till from selling.
  Future<Map<String, dynamic>> config() async {
    try {
      return asMap(await _api.get('/platform/config', signOutOn401: false));
    } on ApiException {
      return const <String, dynamic>{};
    }
  }

  Future<({List<String> roles, List<String> permissions})> permissions() async {
    final Map<String, dynamic> data;
    try {
      data = asMap(await _api.get('/platform/permissions', signOutOn401: false));
    } on ApiException {
      return (roles: <String>[], permissions: <String>[]);
    }
    return (
      roles: (data['roles'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      permissions:
          (data['permissions'] as List?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }
}
