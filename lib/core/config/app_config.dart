/// Build-time constants that are not part of the API surface.
class AppConfig {
  const AppConfig._();

  static const String appName = 'كاشير المطاعم';
  static const String appVersion = '1.0.0';

  /// Ed25519 public key printed by `php artisan pos:license-keys` on the server.
  /// Embedded on purpose: the app must verify a licence with no network.
  static const String licensePublicKey =
      'oNO5suB3jq1EGZ0aAS6ArIPVxYCeZqqQx8dNu3Y5baQ=';

  static const String defaultBaseUrl = 'https://dashboard.tabletrack.app';
  static const String apiSuffix = '/api/application-integration';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);

  /// How often branch data (tables, orders) refreshes while online.
  static const Duration liveRefresh = Duration(minutes: 1);
}
