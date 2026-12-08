import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/database.dart';
import '../../../core/json.dart';
import '../../../core/money.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/models.dart';
import '../../customers/domain/models.dart';
import '../../floor/domain/models.dart';
import '../../orders/domain/models.dart';
import '../domain/cart.dart';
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
      ref.read(connectivityProvider.notifier).markOnline();
      state = state.copyWith(
        categories: categories,
        items: items,
        orderTypes: orderTypes,
        orderType: state.orderType ?? (orderTypes.isEmpty ? null : orderTypes.first),
        servicePercent: taxes.service,
        taxPercent: taxes.tax,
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

  Future<List<OrderType>> _loadOrderTypes() async {
    final services = ref.read(servicesProvider);
    final data = await services.api.get('/pos/order-types', withMachine: true);
    final types = asMapList(data).map(OrderType.fromJson).toList();
    await services.db.into(services.db.kvEntries).insertOnConflictUpdate(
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
  Future<({int service, int tax})> _loadTaxPercentages() async {
    var service = 12;
    var tax = 14;
    try {
      final services = ref.read(servicesProvider);
      final taxes = asMapList(await services.api.get('/pos/taxes'));
      final rates = taxes
          .map((row) => asInt(pick(row, ['percentage', 'rate', 'percent'])) ?? 0)
          .where((rate) => rate > 0)
          .toList();
      if (rates.isNotEmpty) tax = rates.reduce((a, b) => a + b);
    } catch (_) {
      // Keep the design defaults.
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

  void setDiscount(Money discount) =>
      state = state.copyWith(discount: discount.isNegative ? Money.zero : discount);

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

  void removeLine(String lineId) =>
      state = state.copyWith(cart: [...state.cart.where((l) => l.lineId != lineId)]);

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

  /// Builds the exact body `POST /pos/orders` expects. The uuid is generated
  /// once per order so a retry can never duplicate it.
  Map<String, dynamic> buildPayload({
    required String uuid,
    required String action,
    String? approvalToken,
  }) {
    final totals = state.totals;
    final type = state.orderType;
    return {
      'uuid': uuid,
      'items': [for (final line in state.cart) line.toOrderItem()],
      if (type != null) 'order_type': type.name,
      if (type != null) 'order_type_id': type.id,
      if (state.needsTable && state.table != null) 'table_id': state.table!.id,
      if (state.needsTable) 'pax': state.pax,
      if (state.customer != null)
        'customer': {
          'name': state.customer!.name,
          'phone': state.customer!.phone,
          if (state.customer!.email != null) 'email': state.customer!.email,
        },
      if (!state.discount.isZero) ...{
        'discount_type': 'fixed',
        'discount_value': state.discount.toApi(),
        'discount_amount': state.discount.toApi(),
      },
      if (approvalToken != null) 'approval_token': approvalToken,
      'actions': action.isEmpty ? <String>[] : [action],
      'placed_via': 'pos',
      'totals_preview': {
        'subtotal': totals.subtotal.toApi(),
        'service': totals.service.toApi(),
        'tax': totals.tax.toApi(),
        'total': totals.total.toApi(),
      },
    };
  }

  /// Saves the order. `action` is `kot`, `bill`, or empty for a draft.
  Future<PosOrder?> submit({String action = 'kot', String? approvalToken}) async {
    if (state.cart.isEmpty) {
      state = state.copyWith(error: 'السلة فاضية.');
      return null;
    }
    final services = ref.read(servicesProvider);
    final uuid = _uuid.v4();
    final payload = buildPayload(uuid: uuid, action: action, approvalToken: approvalToken);
    state = state.copyWith(submitting: true, clearMessages: true);

    try {
      final data = await services.api.post(
        '/pos/orders',
        body: payload,
        withMachine: true,
      );
      final order = PosOrder.fromJson(asMap(data));
      ref.read(connectivityProvider.notifier).markOnline();
      state = state.copyWith(submitting: false, lastOrder: order, offline: false);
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
      state = state.copyWith(submitting: false, error: error.displayMessage);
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
    final tempNumber = 'OFF-${session.machinePublicId ?? services.deviceId}-$_offlineCounter';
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

  /// Records a payment against a saved order. Cash lands in the drawer on the
  /// server side; the app must not send a drawer movement of its own.
  Future<bool> pay({
    required int orderId,
    required Money amount,
    required String method,
  }) async {
    final services = ref.read(servicesProvider);
    state = state.copyWith(submitting: true, clearMessages: true);
    try {
      await services.api.post(
        '/pos/orders/$orderId/pay',
        body: {'amount': amount.toApi(), 'method': method},
        withMachine: true,
      );
      state = state.copyWith(submitting: false);
      return true;
    } on ApiException catch (error) {
      state = state.copyWith(submitting: false, error: error.displayMessage);
      return false;
    }
  }

  void finishOrder() {
    state = const SaleState();
    Future.microtask(load);
  }
}

final saleProvider = NotifierProvider<SaleController, SaleState>(SaleController.new);
