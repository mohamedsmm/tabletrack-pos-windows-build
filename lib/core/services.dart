import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart' show DatabaseConnection;

import 'package:path_provider/path_provider.dart';

import 'api/api_client.dart';
import 'config/app_config.dart';
import 'db/database.dart';
import 'diag/trace.dart';
import 'license/license.dart';
import 'printing/print_queue.dart';
import 'printing/print_queue_store.dart';
import 'printing/printer_service.dart';
import 'session/session.dart';
import 'storage/secure_store.dart';
import 'sync/branch_mirror.dart';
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
    required this.mirror,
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
  final BranchMirror mirror;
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

    // Jobs the printer did not take survive a restart, so a till that is
    // switched off mid-service still has its tickets.
    final printer = PrinterService(queue: PrintQueue(store: await _printQueueStore()));
    await printer.queue.restore();

    return Services(
      api: api,
      db: db,
      secure: store,
      sessionStore: sessionStore,
      sync: SyncService(db, api, () => effectiveSession),
      mirror: BranchMirror(db, api),
      printer: printer,
      license: const LicenseService(),
      initialSession: effectiveSession,
      deviceId: deviceId,
    );
  }
}

/// The file the print queue keeps unprinted jobs in, or null when the platform
/// has nowhere to write one.
Future<PrintQueueStore?> _printQueueStore() async {
  try {
    final dir = await getApplicationSupportDirectory();
    return FilePrintQueueStore('${dir.path}/print_queue.json');
  } catch (error) {
    trace('print queue store unavailable: $error');
    return null;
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
      mirror: BranchMirror(db, api),
      printer: PrinterService(),
      license: const LicenseService(),
      initialSession: current,
      deviceId: 'POS-TEST',
    );
  }
}
