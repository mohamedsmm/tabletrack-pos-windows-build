import 'package:flutter/foundation.dart';

/// Build-time constants that are not part of the API surface.
class AppConfig {
  const AppConfig._();

  static const String appName = 'كاشير المطاعم';
  // The build stamps the real number with --dart-define=APP_VERSION.
  static const String appVersion =
      String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0');

  /// Ed25519 public key printed by `php artisan pos:license-keys` on the server.
  /// Embedded on purpose: the app must verify a licence with no network.
  static const String licensePublicKey =
      'oNO5suB3jq1EGZ0aAS6ArIPVxYCeZqqQx8dNu3Y5baQ=';

  static const String defaultBaseUrl = 'https://pos.icodet.net';
  static const String apiSuffix = '/api/application-integration';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);

  /// How often the open page and the outbox refresh while the till is open.
  static const Duration liveRefresh = Duration(seconds: 30);

  /// Cleans the address the merchant typed: trims spaces, drops trailing
  /// slashes, and on the web upgrades `http` to `https` when the app itself is
  /// served over https. A browser blocks the plain-http request as mixed
  /// content before it leaves, which the app would otherwise report as
  /// "no internet", so the scheme is fixed here instead.
  static ({String url, bool upgraded}) normalizeServerUrl(String raw) {
    var url = raw.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    var upgraded = false;
    if (kIsWeb && Uri.base.scheme == 'https' && url.toLowerCase().startsWith('http://')) {
      url = 'https://${url.substring('http://'.length)}';
      upgraded = true;
    }
    return (url: url, upgraded: upgraded);
  }
}
