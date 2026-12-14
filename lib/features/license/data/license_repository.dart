import '../../../core/api/api_client.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/json.dart';
import '../../../core/license/license.dart';
import '../../../core/session/session.dart';
import '../domain/license_models.dart';

export '../domain/license_models.dart';

/// The licence the till sells under. The last server answer is kept, so an
/// offline till still checks the signed token against its own expiry and
/// against the server time it last saw.
class LicenseRepository {
  LicenseRepository(this._api, this._cache, this._license);

  final ApiClient _api;
  final KvCache _cache;
  final LicenseService _license;

  // Waits for the server rather than showing the saved licence first, so a suspension is never hidden by it.
  Future<VerifiedLicense> load(Session session) async {
    Future<dynamic> request() => _api.get(
          '/platform/license',
          query: {'pos_machine_token': session.machineToken},
          withUser: session.isSignedIn,
          withMachine: true,
        );
    final data = await _cache.refresh('license', request);
    final snapshot = LicenseSnapshot.fromJson(asMap(data));
    final token = snapshot.token;
    if (token == null) return VerifiedLicense(snapshot: snapshot);
    final payload = await _license.verify(token);
    if (payload == null) {
      return VerifiedLicense(
        snapshot: snapshot,
        verdict: LicenseVerdict.badSignature,
        message: 'توقيع الترخيص غير صحيح.',
      );
    }
    final check = _license.check(
      payload: payload,
      restaurantId: session.restaurantId,
      machinePublicId: session.machinePublicId,
      now: DateTime.now(),
      lastSeenServerTime: snapshot.serverTime,
    );
    return VerifiedLicense(
      snapshot: snapshot,
      payload: payload,
      verdict: check.verdict,
      message: check.message,
    );
  }
}
