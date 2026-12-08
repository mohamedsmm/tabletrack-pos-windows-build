import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

/// Small key/value cache for payloads that do not need their own table
/// (tables, order types, taxes, printers, receipt settings, ...).
class KvEntries extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}

class CachedMenus extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedCategories extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get itemCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One row per item. The full API object (prices per order type, variations,
/// modifier groups) is kept as JSON so a price can be resolved offline.
class CachedItems extends Table {
  IntColumn get id => integer()();
  IntColumn get categoryId => integer().nullable()();
  IntColumn get menuId => integer().nullable()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get payload => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Every write that must reach the server goes here first, then the sync worker
/// drains it in order.
class OutboxEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  // One row per client uuid: a retried enqueue must not duplicate the work.
  @override
  List<Set<Column>> get uniqueKeys => [
        {uuid},
      ];
  TextColumn get uuid => text()();
  TextColumn get kind => text()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  IntColumn get userId => integer().nullable()();
}

class OfflineOrders extends Table {
  TextColumn get uuid => text()();
  TextColumn get payload => text()();
  TextColumn get paymentJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get tempNumber => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get orderId => integer().nullable()();
  TextColumn get realNumber => text().nullable()();
  IntColumn get userId => integer().nullable()();
  TextColumn get userName => text().nullable()();

  @override
  Set<Column> get primaryKey => {uuid};
}

class AuditEvents extends Table {
  TextColumn get clientUuid => text()();
  TextColumn get action => text()();
  DateTimeColumn get happenedAt => dateTime()();
  IntColumn get amountMinor => integer().nullable()();
  IntColumn get orderId => integer().nullable()();
  IntColumn get approvedBy => integer().nullable()();
  BoolColumn get needsReview => boolean().withDefault(const Constant(false))();
  TextColumn get details => text().nullable()();
  BoolColumn get uploaded => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {clientUuid};
}

/// Staff who signed in online on this device: their token plus the slow local
/// PIN hash. The server never sends a PIN or its hash.
class StaffCredentials extends Table {
  IntColumn get userId => integer()();
  TextColumn get name => text()();
  TextColumn get token => text()();
  TextColumn get pinHash => text()();
  IntColumn get failedAttempts => integer().withDefault(const Constant(0))();
  BoolColumn get locked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {userId};
}

/// Newest signed licence tokens first; the app keeps the one with the highest
/// `issued_at` and refuses to go backwards.
class LicenseTokens extends Table {
  IntColumn get issuedAt => integer()();
  TextColumn get token => text()();
  TextColumn get payload => text()();
  IntColumn get validUntil => integer()();
  TextColumn get state => text()();
  DateTimeColumn get storedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {issuedAt};
}

@DriftDatabase(tables: [
  KvEntries,
  CachedMenus,
  CachedCategories,
  CachedItems,
  OutboxEntries,
  OfflineOrders,
  AuditEvents,
  StaffCredentials,
  LicenseTokens,
])
class PosDatabase extends _$PosDatabase {
  PosDatabase(super.e);

  PosDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

  static PosDatabase open() {
    return PosDatabase(LazyDatabase(() async {
      final dir = await getApplicationSupportDirectory();
      final file = File(p.join(dir.path, 'tabletrack_pos.sqlite'));
      await file.parent.create(recursive: true);
      return NativeDatabase.createInBackground(file);
    }));
  }

  Future<void> clearBranchData() async {
    await delete(cachedItems).go();
    await delete(cachedCategories).go();
    await delete(cachedMenus).go();
    await delete(kvEntries).go();
  }
}
