import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/database.dart';
import '../../../core/json.dart';
import '../../../core/money.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../floor/data/floor_repository.dart';
import '../../catalog/domain/models.dart';
import '../../customers/domain/models.dart';
import '../../floor/domain/models.dart';
import '../../orders/domain/models.dart';
import '../../order/data/order_actions.dart';
import '../domain/cart.dart';
import '../domain/order_payload.dart';
import '../domain/sale_state.dart';
export '../domain/sale_state.dart';

class SaleController extends Notifier<SaleState> {
  final _uuid = const Uuid();
  int _offlineCounter = 0;

  @override
  SaleState build() {
    Future.microtask(load);
    return const SaleState();
  }

  CatalogRepository get _catalog {
    final services = ref.read(servicesProvider);
    return CatalogRepository(services.api, services.db);
  }

  Future<void> load() async {
    state = state.copyWith(loading: true, clearMessages: true);
    try {
      final repo = _catalog;
      var categories = await repo.categories();
      var items = await repo.items();
      if (categories.isEmpty || items.isEmpty) {
        await repo.refreshAll();
        await repo.touch();
        categories = await repo.categories();
        items = await repo.items();
      }
      final orderTypes = await _loadOrderTypes();
      final taxes = await _loadTaxPercentages();
      final tables = await _floorTables();
      ref.read(connectivityProvider.notifier).markOnline();
      state = state.copyWith(
        categories: categories,
        items: items,
        orderTypes: orderTypes,
        orderType:
            state.orderType ?? (orderTypes.isEmpty ? null : orderTypes.first),
        servicePercent: taxes.service,
        taxPercent: taxes.tax,
        tables: tables,
        loading: false,
        offline: false,
      );
    } on ApiException catch (error) {
      final repo = _catalog;
      final categories = await repo.categories();
      final items = await repo.items();
      ref.read(connectivityProvider.notifier).report(online: !error.isOffline);
      state = state.copyWith(
        categories: categories,
        items: items,
        loading: false,
        offline: error.isOffline,
        error: error.isOffline ? null : error.displayMessage,
      );
    }
  }

  /// The branch's tables, so the picker opens on real data instead of an empty
  /// grid. A branch with no floor yet is not an error for the sale screen.
  Future<List<PosTable>> _floorTables() async {
    try {
      return await FloorRepository(ref.read(servicesProvider).api).tables();
    } on ApiException {
      return state.tables;
    }
  }

  Future<void> refreshTables() async {
    final tables = await _floorTables();
    state = state.copyWith(tables: tables);
  }

  Future<List<OrderType>> _loadOrderTypes() async {
    final services = ref.read(servicesProvider);
    final data = await services.api.get('/pos/order-types', withMachine: true);
    final types = asMapList(data).map(OrderType.fromJson).toList();
    await services.db
        .into(services.db.kvEntries)
        .insertOnConflictUpdate(
          KvEntriesCompanion.insert(
            key: 'order_types',
            value: '${types.length}',
            updatedAt: DateTime.now(),
          ),
        );
    return types;
  }

  /// Service charge and VAT come from the branch configuration; the design
  /// shows 12% and 14%, which stay the defaults until the server says otherwise.
  /// The branch's own service and tax percentages. Both start at zero: the
  /// server owns the totals, and assuming 12% + 14% here made the cart show a
  /// different total from the one the server saves (180.00 on the test branch,
  /// while the cart claimed 229.82).
  /// The branch's own service and tax percentages, read from
  /// `GET /pos/tax-settings`. They are for the cart's preview only: the order's
  /// real totals always come back from the server with the order itself.
  Future<({int service, int tax})> _loadTaxPercentages() async {
    var service = 0;
    var tax = 0;
    try {
      final services = ref.read(servicesProvider);
      final raw = asMap(await services.api.get('/pos/tax-settings'));
      // The route answers `{success, message, data:{...}}`.
      final settings = raw['data'] is Map ? asMap(raw['data']) : raw;
      service = asInt(pick(settings, ['service_charge_percent'])) ?? 0;
      tax = asInt(pick(settings, ['tax_percent'])) ?? 0;
    } catch (_) {
      // No readable settings: show none rather than invent a rate.
    }
    return (service: service, tax: tax);
  }

  void selectCategory(int? id) => state = id == null
      ? state.copyWith(clearCategory: true)
      : state.copyWith(categoryId: id);

  void setSearch(String value) => state = state.copyWith(search: value);

  void setOrderType(OrderType type) =>
      state = state.copyWith(orderType: type, clearTable: !type.isDineIn);

  void setTable(PosTable table) => state = state.copyWith(table: table);

  void setPax(int pax) => state = state.copyWith(pax: pax < 1 ? 1 : pax);

  void setCustomer(Customer? customer) => customer == null
      ? state.copyWith(clearCustomer: true)
      : state.copyWith(customer: customer);

  void setDiscount(Money discount) => state = state.copyWith(
    discount: discount.isNegative ? Money.zero : discount,
  );

  void addSelection(ItemSelection selection) {
    final line = CartLine.fromSelection(selection, lineId: _uuid.v4());
    state = state.copyWith(cart: [...state.cart, line], clearMessages: true);
  }

  void increment(String lineId) => _changeQuantity(lineId, 1);

  void decrement(String lineId) => _changeQuantity(lineId, -1);

  void _changeQuantity(String lineId, int delta) {
    final next = <CartLine>[];
    for (final line in state.cart) {
      if (line.lineId != lineId) {
        next.add(line);
        continue;
      }
      final quantity = line.quantity + delta;
      if (quantity <= 0) continue;
      next.add(line.copyWith(quantity: quantity));
    }
    state = state.copyWith(cart: next);
  }

  void removeLine(String lineId) => state = state.copyWith(
    cart: [...state.cart.where((l) => l.lineId != lineId)],
  );

  void setLineNote(String lineId, String note) {
    state = state.copyWith(
      cart: [
        for (final line in state.cart)
          line.lineId == lineId ? line.copyWith(note: note) : line,
      ],
    );
  }

  void clearCart() => state = state.copyWith(
    cart: const [],
    discount: Money.zero,
    clearMessages: true,
    clearCustomer: true,
    clearTable: true,
  );

  /// Builds the exact body `POST /pos/orders` expects. The serializer lives in
  /// `order_payload.dart` so it can be executed outside the app too.
  Map<String, dynamic> buildPayload({
    required String uuid,
    required String action,
    String? approvalToken,
  }) => buildOrderPayload(
    state,
    uuid: uuid,
    action: action,
    approvalToken: approvalToken,
  );

  /// Saves the order. `action` is `kot`, `bill`, or empty for a draft.
  Future<PosOrder?> submit({
    String action = 'kot',
    String? approvalToken,
  }) async {
    if (state.cart.isEmpty) {
      state = state.copyWith(error: 'السلة فاضية.');
      return null;
    }
    if (state.orderType == null) {
      // Refused here, not at the server: an order without a type comes back
      // 422 and, on the sync route, takes its whole batch row down with it.
      state = state.copyWith(
        error: 'اختر نوع الأوردر الأول (صالة / توصيل / استلام).',
      );
      return null;
    }
    final services = ref.read(servicesProvider);
    final uuid = _uuid.v4();
    final payload = buildPayload(
      uuid: uuid,
      action: action,
      approvalToken: approvalToken,
    );
    state = state.copyWith(submitting: true, clearMessages: true, approvalRequired: false);

    try {
      final data = await services.api.post(
        '/pos/orders',
        body: payload,
        withMachine: true,
      );
      final order = PosOrder.fromJson(asMap(data));
      ref.read(connectivityProvider.notifier).markOnline();
      state = state.copyWith(
        submitting: false,
        lastOrder: order,
        offline: false,
      );
      return order;
    } on ApiException catch (error) {
      if (error.isOffline) {
        final order = await _queueOffline(uuid: uuid, payload: payload);
        state = state.copyWith(
          submitting: false,
          offline: true,
          lastOrder: order,
          info: 'الطلب اتحفظ على الجهاز وهيرتفع للسيرفر أول ما النت يرجع.',
        );
        return order;
      }
      state = state.copyWith(
        submitting: false,
        error: error.displayMessage,
        approvalRequired: error.needsManager,
      );
      return null;
    }
  }

  Future<PosOrder> _queueOffline({
    required String uuid,
    required Map<String, dynamic> payload,
  }) async {
    final services = ref.read(servicesProvider);
    final session = ref.read(sessionProvider);
    _offlineCounter++;
    final tempNumber =
        'OFF-${session.machinePublicId ?? services.deviceId}-$_offlineCounter';
    await services.sync.queueOfflineOrder(
      uuid: uuid,
      payload: payload,
      tempNumber: tempNumber,
      userId: session.userId,
      userName: session.userName,
      createdAt: DateTime.now(),
    );
    final totals = state.totals;
    return PosOrder(
      id: 0,
      orderNumber: tempNumber,
      status: 'placed',
      orderStatus: 'placed',
      total: totals.total,
      amountPaid: Money.zero,
      orderTypeName: state.orderType?.name,
      tableName: state.table?.code,
      customerName: state.customer?.name,
      createdAt: DateTime.now(),
      itemsCount: state.itemCount,
      tempNumber: tempNumber,
    );
  }

  /// The last payment as the server reported it: what it applied, the change it
  /// says is due, and whether the table was freed. The cashier's receipt panel
  /// reads these, never a local subtraction.
  ({Money paid, Money change, bool tableFreed})? lastReceipt;

  /// Records a payment against a saved order. Cash lands in the drawer on the
  /// server side; the app must not send a drawer movement of its own.
  Future<bool> pay({
    required int orderId,
    required Money amount,
    required String method,
  }) async {
    final services = ref.read(servicesProvider);
    state = state.copyWith(submitting: true, clearMessages: true);
    // One uuid per payment, written to the outbox first: a dropped connection
    // leaves it queued instead of losing the payment or doubling it on retry.
    final result = await OrderActions(services.sync)
        .pay(orderId: orderId, amount: amount, method: method);
    switch (result.state) {
      case WriteState.sent:
        final reply = result.response ?? const <String, dynamic>{};
        final change = reply['change_due'];
        lastReceipt = (
          paid: Money.fromJson(reply['amount_paid'] ?? 0),
          change: Money.fromJson(change ?? 0),
          tableFreed: reply['table_freed'] == true,
        );
        state = state.copyWith(
          submitting: false,
          info: change == null
              ? 'تم تسجيل الدفعة.'
              : 'تم تسجيل الدفعة. الباقي ${Money.fromJson(change).format()} ج.م.',
        );
        return true;
      case WriteState.queued:
        state = state.copyWith(
          submitting: false,
          offline: true,
          info: 'الدفعة محفوظة على الجهاز وهتترفع أول ما النت يرجع.',
        );
        return true;
      case WriteState.failed:
        state = state.copyWith(
          submitting: false,
          error: result.reason ?? 'رفض السيرفر الدفعة.',
        );
        return false;
    }
  }

  void finishOrder() {
    state = const SaleState();
    Future.microtask(load);
  }
}

final saleProvider = NotifierProvider<SaleController, SaleState>(
  SaleController.new,
);
