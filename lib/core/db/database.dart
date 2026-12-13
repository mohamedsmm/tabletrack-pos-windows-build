import 'package:drift/drift.dart';

import 'database_platform_io.dart'
    if (dart.library.js_interop) 'database_platform_web.dart'
    as platform;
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

/// إعدادات الضريبة على الفرع: صف واحد لكل فرع. يُقرأ ويُكتب محليًا أولًا،
/// و`pendingSync` يعني إن التغيير لسه ما وصلش للسيرفر.
class TaxSettingsRows extends Table {
  IntColumn get branchId => integer()();
  TextColumn get mode => text().withDefault(const Constant('order'))();
  BoolColumn get inclusive => boolean().withDefault(const Constant(false))();
  BoolColumn get chargesInBase => boolean().withDefault(const Constant(false))();
  // رسوم الخدمة تُعدّل من لوحة التحكم، فبتتخزن كما وصلت عشان الفاتورة تتحسب
  // بنفس القواعد بدون إنترنت.
  TextColumn get chargesJson => text().nullable()();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(false))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {branchId};
}

/// الضرائب نفسها. الصف الجديد بياخد رقم سالب محلي لحد ما السيرفر يديه رقم،
/// و`deleted` علامة حذف عشان الحذف يتم محليًا ويتزامن بعدين.
class TaxRows extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  RealColumn get percent => real()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(false))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// المنيو: أقسام وأصناف بتتعدّل من البرنامج، فبتتحفظ على الجهاز أولًا
/// وتتزامن بـ/pos/categories و /pos/items. الصور تفضل رفع للسيرفر.
class MenuCategoryRows extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(false))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class MenuItemRows extends Table {
  IntColumn get id => integer()();
  IntColumn get categoryId => integer().nullable()();
  IntColumn get menuId => integer().nullable()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  IntColumn get priceMinor => integer().withDefault(const Constant(0))();
  BoolColumn get isAvailable => boolean().withDefault(const Constant(true))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(false))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// الموظفون: الاسم والإيميل والهاتف والدور كما وصلت من /pos/staff.
/// كلمات المرور ورموز الدخول لا تُخزن هنا: تغييرها يحتاج اتصالًا بالسيرفر.
class StaffRows extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get email => text().nullable()();
  IntColumn get branchId => integer().nullable()();
  TextColumn get roleName => text().nullable()();
  IntColumn get roleId => integer().nullable()();
  TextColumn get phone => text().nullable()();
  BoolColumn get hasPin => boolean().withDefault(const Constant(false))();
  TextColumn get permissionsJson => text().nullable()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(false))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// طابعات الفرع: إعداد بيتعدّل من البرنامج، فبيتحفظ على الجهاز أولًا
/// ويتزامن بـPOST/PUT/DELETE /platform/printers.
class PrinterRows extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get paper => text().withDefault(const Constant('thermal80mm'))();
  TextColumn get kitchenIdsJson => text().nullable()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get opensDrawer => boolean().withDefault(const Constant(false))();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(false))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// طرق الدفع: تُقرأ من السيرفر وتُخزن على الجهاز كما وصلت، فشاشة الدفع
/// تفتح بدون إنترنت. لا يوجد مسار كتابة، فالتفعيل من لوحة التحكم.
class PaymentMethodRows extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get key => text().nullable()();
  BoolColumn get isDue => boolean().withDefault(const Constant(false))();
  TextColumn get rawJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// إعدادات التوصيل: صف واحد لكل فرع، بيتخزن على الجهاز عشان شاشة التوصيل
/// تفتح بدون إنترنت. لا يوجد مسار كتابة، فمفيش طابور رفع.
class DeliverySettingsRows extends Table {
  IntColumn get branchId => integer()();
  TextColumn get feeType => text().withDefault(const Constant('fixed'))();
  IntColumn get fixedFeeMinor => integer().withDefault(const Constant(0))();
  IntColumn get perDistanceRateMinor => integer().withDefault(const Constant(0))();
  TextColumn get unit => text().withDefault(const Constant('km'))();
  IntColumn get freeOverMinor => integer().nullable()();
  TextColumn get tiersJson => text().nullable()();
  BoolColumn get enabled => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {branchId};
}

/// أنواع الطلبات ومحطات المطبخ: تُقرأ من السيرفر مرة وتُخزن على الجهاز،
/// فالشاشة تفتح بدون إنترنت. لا يوجد مسار كتابة لها، فهي للقراءة فقط.
class OrderTypeRows extends Table {
  IntColumn get id => integer()();
  TextColumn get slug => text()();
  TextColumn get name => text()();
  TextColumn get type => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class KitchenRows extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  IntColumn get printerId => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// الصالات (areas) والطاولات: بيانات الإعداد اللي بتتعدّل من البرنامج،
/// منفصلة عن حالة الطاولة اللحظية اللي بتيجي من الطلبات.
class AreaRows extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(false))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class TableRows extends Table {
  IntColumn get id => integer()();
  TextColumn get code => text()();
  IntColumn get areaId => integer().nullable()();
  IntColumn get seats => integer().withDefault(const Constant(0))();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(false))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// الأدوار: الاسم والصلاحيات كما وصلت من GET /pos/roles. الصلاحيات بتتخزن
/// كنص JSON عشان الشاشة تعرضها بدون إنترنت.
class RoleRows extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  IntColumn get usersCount => integer().withDefault(const Constant(0))();
  TextColumn get permissionsJson => text().nullable()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(false))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// ملف المطعم: الاسم اللي بيتعدّل من البرنامج، مع كامل الكائن اللي رجع من
/// GET /pos/restaurant عشان الـPUT يرجّعه بنفس شكله ويغيّر الاسم فقط.
class RestaurantProfileRows extends Table {
  IntColumn get branchId => integer()();
  TextColumn get name => text()();
  TextColumn get payloadJson => text()();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(false))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {branchId};
}

/// إعدادات الإيصال: أي أجزاء الفاتورة تُطبع. صف واحد لكل فرع، ويتزامن
/// بـPUT /platform/receipt-settings.
class ReceiptSettingsRows extends Table {
  IntColumn get branchId => integer()();
  BoolColumn get showCustomer => boolean().withDefault(const Constant(true))();
  BoolColumn get showTable => boolean().withDefault(const Constant(true))();
  BoolColumn get showPayments => boolean().withDefault(const Constant(true))();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(false))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {branchId};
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

  /// The server's reply for this write, kept so the screen can show what the
  /// server decided (change due, the new allowed-next lists) without asking
  /// again and without recomputing money on the device.
  TextColumn get responseJson => text().nullable()();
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

  /// The server's own refusal text when a sync is rejected (422 and friends).
  /// A failed order keeps its reason, so the cashier sees why it did not go up.
  TextColumn get lastError => text().nullable()();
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

@DriftDatabase(
  tables: [
    KvEntries,
    CachedMenus,
    CachedCategories,
    CachedItems,
    OutboxEntries,
    OfflineOrders,
    AuditEvents,
    StaffCredentials,
    LicenseTokens,
    TaxSettingsRows,
    TaxRows,
    ReceiptSettingsRows,
    RestaurantProfileRows,
    RoleRows,
    AreaRows,
    TableRows,
    OrderTypeRows,
    KitchenRows,
    DeliverySettingsRows,
    PaymentMethodRows,
    PrinterRows,
    StaffRows,
    MenuCategoryRows,
    MenuItemRows,
  ],
)
class PosDatabase extends _$PosDatabase {
  PosDatabase(super.e);

  PosDatabase.memory() : super(platform.openMemoryDatabase());

  /// The browser keeps no local database at all. Anything that reaches for one
  /// there is a bug, and it fails loudly instead of quietly opening
  /// sqlite-on-wasm behind the screens.
  PosDatabase.unavailable()
      : super(LazyDatabase(
            () async => throw StateError('no local database in the browser')));

  @override
  int get schemaVersion => 12;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        // v2: settings tables. Written as an explicit step so an old till is
        // upgraded on purpose, not as a side effect of beforeOpen.
        onUpgrade: (migrator, from, to) async {
          if (from < 2) {
            await migrator.createTable(taxSettingsRows);
            await migrator.createTable(taxRows);
          }
          if (from < 3) {
            await migrator.createTable(receiptSettingsRows);
          }
          if (from < 4) {
            await migrator.createTable(restaurantProfileRows);
          }
          if (from < 5) {
            await migrator.createTable(roleRows);
          }
          if (from < 6) {
            await migrator.createTable(areaRows);
            await migrator.createTable(tableRows);
          }
          if (from < 7) {
            await migrator.createTable(orderTypeRows);
            await migrator.createTable(kitchenRows);
          }
          if (from < 8) {
            await migrator.createTable(deliverySettingsRows);
          }
          if (from < 9) {
            await migrator.createTable(paymentMethodRows);
          }
          if (from < 10) {
            await migrator.createTable(printerRows);
          }
          if (from < 11) {
            await migrator.createTable(staffRows);
          }
          if (from < 12) {
            await migrator.createTable(menuCategoryRows);
            await migrator.createTable(menuItemRows);
          }
        },
        // Columns were added without a schema bump, so older tills lack them and every write to them failed.
        beforeOpen: (details) async {
          final migrator = createMigrator();
          for (final table in allTables) {
            final rows = await customSelect('PRAGMA table_info(${table.actualTableName})').get();
            if (rows.isEmpty) {
              await migrator.createTable(table);
              continue;
            }
            final existing = {for (final row in rows) row.read<String>('name')};
            for (final column in table.$columns) {
              if (!existing.contains(column.name)) await migrator.addColumn(table, column);
            }
          }
        },
      );

  /// Opens the store the current platform can actually run: a file through
  /// `NativeDatabase` on desktop and mobile, sqlite-on-wasm in the browser.
  static PosDatabase open() => PosDatabase(platform.openPlatformDatabase());

  // VACUUM INTO writes a consistent copy while the till keeps selling.
  Future<void> backupTo(String path) async {
    await platform.clearBackupTarget(path);
    await customStatement('VACUUM INTO ?', [path]);
  }

  // Takes effect on the next start; the screen restarts the app right after.
  Future<void> stageRestore(String path) => platform.stageRestore(path);

  Future<void> restartApp() => platform.restartApp();

  Future<String?> readKv(String key) async {
    final row = await (select(kvEntries)..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> writeKv(String key, String value) => into(kvEntries).insertOnConflictUpdate(
        KvEntriesCompanion.insert(key: key, value: value, updatedAt: DateTime.now()),
      );

  // The till keeps one branch's setup; another branch's copy is dropped before it can be shown or printed.
  Future<void> keepBranch(String scope) async {
    final kept = await readKv(_branchKey);
    if (kept == scope) return;
    if (kept != null) await _clearBranchData();
    await writeKv(_branchKey, scope);
  }

  static const _branchKey = 'device.branch';

  // Device settings, the branch copy (which checks its own scope) and the queues stay.
  static const _deviceKeys = ['device.', 'lan.', 'hub.state', 'mirror.', 'backup.', 'shift.', 'pos.'];

  Future<void> _clearBranchData() => transaction(() async {
        for (final TableInfo table in <TableInfo>[
          cachedItems, cachedCategories, cachedMenus, taxSettingsRows, taxRows, receiptSettingsRows,
          restaurantProfileRows, roleRows, areaRows, tableRows, orderTypeRows, kitchenRows,
          deliverySettingsRows, paymentMethodRows, printerRows, staffRows, menuCategoryRows, menuItemRows,
        ]) {
          await delete(table).go();
        }
        await (delete(kvEntries)
              ..where((t) => Expression.and([for (final prefix in _deviceKeys) t.key.like('$prefix%').not()])))
            .go();
      });
}

// SUMMARY
// Local store of the till: cached menu and settings, offline orders, the outbox of writes,
// audit events and staff sign-ins, with a consistent backup copy and a staged restore. The
// cached setup belongs to one branch and is dropped when the till starts serving another.
