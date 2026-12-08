import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart' show DatabaseConnection;

import 'api/api_client.dart';
import 'config/app_config.dart';
import 'db/database.dart';
import 'license/license.dart';
import 'printing/printer_service.dart';
import 'session/session.dart';
import 'storage/secure_store.dart';
import 'sync/sync_service.dart';

/// The object graph, built once at start-up and handed to the widget tree.
/// Tests build the same object with a memory database and a memory store.
class Services {
  Services({
    required this.api,
    required this.db,
    required this.secure,
    required this.sessionStore,
    required this.sync,
    required this.printer,
    required this.license,
    required this.initialSession,
    required this.deviceId,
  });

  final ApiClient api;
  final PosDatabase db;
  final SecureStore secure;
  final SessionStore sessionStore;
  final SyncService sync;
  final PrinterService printer;
  final LicenseService license;
  final Session initialSession;
  final String deviceId;

  static Future<Services> boot() async {
    final store = FlutterSecureStore();
    final sessionStore = SessionStore(store);
    final session = await sessionStore.load();

    var deviceId = await sessionStore.readDeviceId();
    if (deviceId == null || deviceId.isEmpty) {
      deviceId = 'POS-${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase()}';
      await sessionStore.writeDeviceId(deviceId);
    }

    final api = ApiClient(baseUrl: session.baseUrl ?? AppConfig.defaultBaseUrl);
    api.userToken = session.userToken;
    api.machineToken = session.machineToken;

    final db = kIsWeb ? PosDatabase.unavailable() : PosDatabase.open();
    final effectiveSession =
        session.deviceId == null ? session.copyWith(deviceId: deviceId) : session;
    if (session.deviceId == null) await sessionStore.save(effectiveSession);

    return Services(
      api: api,
      db: db,
      secure: store,
      sessionStore: sessionStore,
      sync: SyncService(db, api, () => effectiveSession),
      printer: const PrinterService(),
      license: const LicenseService(),
      initialSession: effectiveSession,
      deviceId: deviceId,
    );
  }
}

/// Used by tests and the design-preview harness: same graph, memory storage.
class FakeServices {
  FakeServices._();

  static Services build({Session? session, DatabaseConnection? connection}) {
    final store = MemorySecureStore();
    final sessionStore = SessionStore(store);
    final api = ApiClient();
    final db = connection == null ? PosDatabase.memory() : PosDatabase(connection);
    final current = session ?? Session(deviceId: 'POS-TEST');
    return Services(
      api: api,
      db: db,
      secure: store,
      sessionStore: sessionStore,
      sync: SyncService(db, api, () => current),
      printer: const PrinterService(),
      license: const LicenseService(),
      initialSession: current,
      deviceId: 'POS-TEST',
    );
  }
}
