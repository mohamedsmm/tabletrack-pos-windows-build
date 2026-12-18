import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../app/providers.dart';
import '../../../core/diag/trace.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/json.dart';
import '../../../core/money.dart';
import '../../../core/sync/device_profile.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../floor/data/floor_repository.dart';
import '../../catalog/domain/models.dart';
import '../../customers/domain/models.dart';
import '../../delivery/domain/models.dart';
import '../../staff/domain/models.dart';
import '../../floor/domain/models.dart';
import '../../orders/data/orders_repository.dart';
import '../../orders/domain/models.dart';
import '../../order/data/order_actions.dart';
import '../../taxes/domain/models.dart';
import '../domain/cart.dart';
import '../domain/order_payload.dart';
import '../domain/sale_state.dart';
export '../domain/sale_state.dart';

class SaleController extends Notifier<SaleState> {
  final _uuid = const Uuid();
  Timer? _searchTimer;
  StreamSubscription<void>? _uploads;

  @override
  SaleState build() {
    _uploads = ref.read(servicesProvider).sync.changes.listen((_) => _adoptUploaded());
    ref.onDispose(() {
      _searchTimer?.cancel();
      _uploads?.cancel();
    });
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
      // The local cache is an optimisation, not a gate: when the database is
      // unusable the menu still comes straight from the API.
      var categories = <ItemCategory>[];
      var items = <MenuItem>[];
      // On the web the local database is not part of the menu path at all: it
      // hung the screen once and the API answers in milliseconds.
      if (!kIsWeb) try {
        // The browser's local database can hang instead of failing, so the
        // cache read is bounded: past three seconds the menu comes from the API.
        categories = await repo.categories().timeout(const Duration(seconds: 3));
        items = await repo.items().timeout(const Duration(seconds: 3));
      } catch (error) {
        trace('menu cache read failed: $error');
      }
      trace('menu load start cache=${categories.length}/${items.length}');
      // Shown before the network is asked, so an offline start keeps the menu
      // even when the calls below fail.
      state = state.copyWith(categories: categories, items: items);
      if (categories.isEmpty || items.isEmpty) {
        final fetched = await _refreshCatalog(repo);
        categories = fetched.categories;
        items = fetched.items;
      } else {
        unawaited(_refreshCatalogIfStale(repo));
      }
      final orderTypes = _orderedTypes(await _loadOrderTypes());
      final pricing = await _loadPricing();
      final tables = await _floorTables();
      unawaited(_refreshDeviceProfile());
      trace('menu load done categories=${categories.length} items=${items.length} '
          'types=${orderTypes.length} tables=${tables.length}');
      ref.read(connectivityProvider.notifier).markOnline();
      state = state.copyWith(
        categories: categories,
        items: items,
        orderTypes: orderTypes,
        orderType: state.orderType ??
            (orderTypes.isEmpty ? null : orderTypes.first),
        pricing: pricing,
        tables: tables,
        loading: false,
        offline: false,
      );
    } on ApiException catch (error) {
      ref.read(connectivityProvider.notifier).report(online: !error.isOffline);
      state = state.copyWith(
        loading: false,
        offline: error.isOffline,
        error: error.isOffline ? null : error.displayMessage,
      );
    }
  }

  /// The design's tabs read صالة، تيك أواي، توصيل, and صالة is the default the
  /// cashier starts on. The server's order is not guaranteed to match either.
  List<OrderType> _orderedTypes(List<OrderType> types) {
    int rank(OrderType type) {
      final slug = type.slug;
      if (slug.contains('dine') || type.name.contains('صالة')) return 0;
      if (slug.contains('take') || slug.contains('pickup') || type.name.contains('تيك')) {
        return 1;
      }
      if (slug.contains('deliver') || type.name.contains('توصيل')) return 2;
      return 3;
    }

    final sorted = [...types];
    sorted.sort((a, b) => rank(a).compareTo(rank(b)));
    return sorted;
  }

  Future<({List<ItemCategory> categories, List<MenuItem> items})> _refreshCatalog(
    CatalogRepository repo,
  ) async {
    final fetched = await repo.refreshAll();
    trace('menu fetched ${fetched.categories.length}/${fetched.items.length}');
    if (!kIsWeb) {
      try {
        await repo.touch().timeout(const Duration(seconds: 2));
      } catch (error) {
        trace('catalog touch failed: $error');
      }
    }
    return fetched;
  }

  /// Prices and items changed on the dashboard reach the till within
  /// [_catalogMaxAge] instead of only on a reinstall.
  static const _catalogMaxAge = Duration(minutes: 10);

  Future<void> _refreshCatalogIfStale(CatalogRepository repo) async {
    try {
      final at = await repo.lastUpdated().timeout(const Duration(seconds: 2));
      if (at != null && DateTime.now().difference(at) < _catalogMaxAge) return;
      final fetched = await _refreshCatalog(repo);
      state = state.copyWith(categories: fetched.categories, items: fetched.items);
    } catch (error) {
      trace('menu background refresh failed: $error');
    }
  }

  KvCache get _kv => KvCache(ref.read(servicesProvider).db);

  Future<void> _refreshDeviceProfile() async {
    try {
      await ref.read(servicesProvider).sync.refreshDeviceProfile();
    } catch (error) {
      // The saved profile keeps working until the server answers again.
      trace('device profile refresh failed: $error');
    }
  }

  /// The branch's tables, so the picker opens on real data instead of an empty
  /// grid. A branch with no floor yet is not an error for the sale screen.
  Future<List<PosTable>> _floorTables() async {
    try {
      return await FloorRepository(ref.read(servicesProvider).api, _kv).tables();
    } on ApiException {
      return state.tables;
    }
  }

  Future<void> refreshTables() async {
    final tables = await _floorTables();
    state = state.copyWith(tables: tables);
  }

  Future<List<OrderType>> _loadOrderTypes() async {
    final api = ref.read(servicesProvider).api;
    final data = await _kv.fetch(
      'order_types',
      () => api.get('/pos/order-types', withMachine: true),
    );
    return asMapList(data).map(OrderType.fromJson).toList();
  }

  // The full rules, not the summed percentages: charges belong to order types and tax may sit in the price.
  Future<TaxSettings> _loadPricing() async {
    try {
      final api = ref.read(servicesProvider).api;
      final raw = asMap(await _kv.fetch('tax_settings', () => api.get('/pos/tax-settings')));
      return TaxSettings.fromJson(raw['data'] is Map ? asMap(raw['data']) : raw);
    } catch (_) {
      return TaxSettings.none;
    }
  }

  void selectCategory(int? id) => state = id == null
      ? state.copyWith(clearCategory: true)
      : state.copyWith(categoryId: id);

  /// The search box filters after a short pause instead of on every keystroke,
  /// so typing stays smooth on a big menu. The text field keeps its own text;
  /// this only decides when the grid re-filters.
  void setSearch(String value) {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 220), () {
      state = state.copyWith(search: value);
    });
  }

  void setOrderType(OrderType type) => state = state.copyWith(
    orderType: type,
    clearTable: !type.isDineIn,
    clearAppendTo: true,
  );

  void setDelivery(Customer customer, String address, DeliveryExecutive driver, Money fee) => state =
      state.copyWith(customer: customer, deliveryAddress: address, driver: driver, deliveryFee: fee, clearMessages: true);

  void setTable(PosTable table) =>
      state = state.copyWith(table: table, clearAppendTo: true);

  /// Opens the sale on a table from the floor: a free table starts a new
  /// dine-in order, a running one adds to the order already open on it.
  void startOnTable(PosTable table, {PosOrder? openOrder}) {
    OrderType? dineIn;
    for (final type in state.orderTypes) {
      if (type.isDineIn) {
        dineIn = type;
        break;
      }
    }
    state = state.copyWith(
      cart: const [],
      discount: Money.zero,
      discountPercent: 0,
      orderType: dineIn,
      table: table,
      appendTo: openOrder,
      clearAppendTo: openOrder == null,
      clearLastOrder: true,
      clearCustomer: true,
      orderNote: '',
      clearWaiter: true,
      clearMessages: true,
    );
    Future.microtask(_refreshOpenOrder);
  }

  // Opens the sale on an order picked from the orders screen, adding to it instead of starting a new one.
  void startOnOrder(PosOrder order) {
    state = state.copyWith(
      cart: const [],
      discount: Money.zero,
      discountPercent: 0,
      appendTo: order,
      clearLastOrder: true,
      clearMessages: true,
    );
    Future.microtask(_refreshOpenOrder);
  }

  // A list row carries no lines or allowed next statuses; the detail does.
  Future<void> _refreshOpenOrder() async {
    final order = state.appendTo;
    if (order == null) return;
    try {
      final fresh = await OrdersRepository(ref.read(servicesProvider).api).get(order.id);
      if (state.appendTo?.id == fresh.id) state = state.copyWith(appendTo: fresh);
    } on ApiException catch (error) {
      state = state.copyWith(error: error.displayMessage);
    }
  }

  // Lines already on the order change on the server; the cart only ever holds new ones.
  Future<void> changeOrderLine(OrderLine line, int quantity) async {
    final order = state.appendTo;
    if (order == null || state.submitting) return;
    final orders = OrdersRepository(ref.read(servicesProvider).api);
    state = state.copyWith(submitting: true, clearMessages: true);
    try {
      if (quantity < 1) {
        await orders.removeItem(order.id, line.id);
      } else {
        await orders.changeItemQuantity(order.id, line.id, quantity);
      }
      state = state.copyWith(submitting: false, appendTo: await orders.get(order.id));
    } on ApiException catch (error) {
      state = state.copyWith(submitting: false, error: _lineRefusal(error));
    }
  }

  String _lineRefusal(ApiException error) {
    final message = error.message.toLowerCase();
    if (message.contains('last item')) {
      return 'هذا آخر صنف في الطلب. لإلغاء الطلب كله استخدم «إلغاء الطلب» من شاشة الطلبات.';
    }
    if (message.contains('after payment') || message.contains('paid or cancelled')) {
      return 'لا يمكن تعديل أصناف طلب بعد الدفع. استخدم المرتجع أو إلغاء الطلب.';
    }
    return error.displayMessage;
  }

  Future<PosOrder?> closeBill() async {
    final order = state.appendTo;
    if (order == null || state.submitting) return null;
    state = state.copyWith(submitting: true, clearMessages: true);
    try {
      final fresh = await OrdersRepository(ref.read(servicesProvider).api).closeBill(order);
      state = state.copyWith(submitting: false, appendTo: fresh);
      return fresh;
    } on ApiException catch (error) {
      state = state.copyWith(submitting: false, error: error.displayMessage);
      return null;
    }
  }

  void setPax(int pax) => state = state.copyWith(pax: pax < 1 ? 1 : pax);

  // A fresh delivery order for a caller; the delivery details are asked for next.
  void startDelivery(Customer customer) {
    OrderType? delivery;
    for (final type in state.orderTypes) {
      if (type.isDelivery) {
        delivery = type;
        break;
      }
    }
    state = state.copyWith(
      cart: const [],
      discount: Money.zero,
      discountPercent: 0,
      orderNote: '',
      clearWaiter: true,
      clearCustomer: true,
      clearTable: true,
      clearAppendTo: true,
      clearLastOrder: true,
      clearMessages: true,
    );
    state = state.copyWith(orderType: delivery, customer: customer);
  }

  void setCustomer(Customer? customer) => state = customer == null
      ? state.copyWith(clearCustomer: true)
      : state.copyWith(customer: customer);

  void setDiscount(Money discount, {int percent = 0}) => state = state.copyWith(
    discount: discount.isNegative || percent > 0 ? Money.zero : discount,
    discountPercent: percent.clamp(0, 100),
  );

  void setOrderNote(String note) => state = state.copyWith(orderNote: note.trim());

  void setWaiter(StaffMember? waiter) =>
      state = waiter == null ? state.copyWith(clearWaiter: true) : state.copyWith(waiter: waiter);

  void addSelection(ItemSelection selection) {
    final line = CartLine.fromSelection(selection, lineId: _uuid.v4());
    final index = state.cart.indexWhere((existing) => existing.sameOrderAs(line));
    if (index < 0) {
      state = state.copyWith(cart: [...state.cart, line], clearMessages: true);
      return;
    }
    final cart = [...state.cart];
    cart[index] = cart[index].copyWith(quantity: cart[index].quantity + line.quantity);
    state = state.copyWith(cart: cart, clearMessages: true);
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

  void setLineNote(String lineId, String note) {
    state = state.copyWith(
      cart: [
        for (final line in state.cart)
          line.lineId == lineId ? line.copyWith(note: note) : line,
      ],
    );
  }

  // Empties the lines only; the table, order type and customer stay for the next try.
  void emptyCart() => state = state.copyWith(
    cart: const [],
    discount: Money.zero,
    discountPercent: 0,
    clearMessages: true,
  );

  void clearCart() => state = state.copyWith(
    cart: const [],
    discount: Money.zero,
    discountPercent: 0,
    orderNote: '',
    clearWaiter: true,
    clearMessages: true,
    clearCustomer: true,
    clearTable: true,
    clearAppendTo: true,
    // The next cart is a new sale; paying it must not reuse the order just sent.
    clearLastOrder: true,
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

  /// The uuid of the current cart's create attempt, and the cart it belongs
  /// to. It stays the same across retries *and* across a second press after the
  /// first succeeded, so the server answers with the same order instead of
  /// creating a duplicate. A different cart gets a new key.
  String? _pendingUuid;
  String? _pendingFingerprint;

  // Set when TableTrack refused the last create until a manager approves the discount.
  bool needsManager = false;

  String get _cartFingerprint => [
        for (final line in state.cart) '${line.lineId}x${line.quantity}',
        state.orderType?.slug ?? '',
        state.table?.id.toString() ?? '',
        state.customer?.phone ?? '',
        state.totals.discount.minor.toString(),
      ].join('|');

  /// Saves the order. `action` is `kot`, `bill`, or empty for a draft.
  Future<PosOrder?> submit({
    String action = 'kot',
    String? approvalToken,
  }) async {
    // A second tap while the first create is in flight used to send a second
    // uuid, and the server created a second order for it.
    if (state.submitting) return null;
    needsManager = false;
    if (state.cart.isEmpty) {
      state = state.copyWith(error: 'السلة فارغة.');
      return null;
    }
    final target = state.appendTo;
    if (target != null) return _addToOpenOrder(target, action);
    if (state.orderType == null) {
      // Refused here, not at the server: an order without a type comes back
      // 422 and, on the sync route, takes its whole batch row down with it.
      state = state.copyWith(
        error: 'اختر نوع الطلب أولًا (صالة / توصيل / استلام).',
      );
      return null;
    }
    if (state.missingDetails case final missing?) {
      state = state.copyWith(error: missing);
      return null;
    }
    final services = ref.read(servicesProvider);
    final fingerprint = _cartFingerprint;
    if (_pendingFingerprint != fingerprint) {
      _pendingFingerprint = fingerprint;
      _pendingUuid = null;
    }
    final uuid = _pendingUuid ??= _uuid.v4();
    final payload = buildPayload(
      uuid: uuid,
      action: action,
      approvalToken: approvalToken,
    );
    final profile = await services.sync.deviceProfile();
    // A discount may need a manager, which only the server can confirm, so it keeps the online path.
    if (profile.savesLocallyFirst && state.totals.discount.isZero) {
      return _saveLocalFirst(uuid: uuid, payload: payload, profile: profile);
    }
    state = state.copyWith(submitting: true, clearMessages: true);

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
          info: 'حُفظ الطلب على الجهاز وسيُرفع إلى السيرفر عند عودة الاتصال.',
        );
        return order;
      }
      needsManager = error.needsManager;
      state = state.copyWith(submitting: false, error: error.displayMessage);
      return null;
    } catch (error) {
      // Any other failure must still end the save, or every later tap is ignored as a double tap.
      trace('order submit failed: $error');
      state = state.copyWith(submitting: false, error: 'تعذّر حفظ الطلب: ${cashierMessage(error)}');
      return null;
    }
  }

  /// The backend refuses a second order on a table that has one open, so the
  /// cart goes onto that order and only the new lines reach the kitchen.
  Future<PosOrder?> _addToOpenOrder(PosOrder target, String action) async {
    final services = ref.read(servicesProvider);
    if ((await services.sync.deviceProfile()).savesLocallyFirst) {
      return _addToOpenOrderFirst(target, action);
    }
    final orders = OrdersRepository(services.api);
    state = state.copyWith(submitting: true, clearMessages: true);
    try {
      final added = await orders.addItems(
        target.id,
        [for (final line in state.cart) line.toOrderItem()],
      );
      if (action.isNotEmpty && added.isNotEmpty) {
        await OrderActions(services.sync).kot(orderId: target.id, itemIds: added);
      }
      final order = await orders.get(target.id);
      ref.read(connectivityProvider.notifier).markOnline();
      state = state.copyWith(submitting: false, lastOrder: order, appendTo: order);
      return order;
    } on ApiException catch (error) {
      state = state.copyWith(
        submitting: false,
        offline: error.isOffline,
        error: error.isOffline
            ? 'الإضافة على طلب مفتوح تحتاج اتصالًا بالسيرفر.'
            : error.displayMessage,
      );
      return null;
    } catch (error) {
      trace('add to order failed: $error');
      state = state.copyWith(submitting: false, error: 'تعذّرت إضافة الأصناف: ${cashierMessage(error)}');
      return null;
    }
  }

  Future<PosOrder?> _addToOpenOrderFirst(PosOrder target, String action) async {
    final sync = ref.read(servicesProvider).sync;
    state = state.copyWith(submitting: true, clearMessages: true);
    try {
      final waiting = await sync.queueOrderItems(
        orderId: target.id,
        items: [for (final line in state.cart) line.toOrderItem()],
        kot: action.isNotEmpty,
      );
      final order = waiting
          ? target.withAddedLines(cartLines(), state.totals.total)
          : await OrdersRepository(ref.read(servicesProvider).api).get(target.id);
      state = state.copyWith(submitting: false, lastOrder: order, appendTo: order);
      if (waiting) unawaited(sync.flush().then((_) => _adoptServerOrder(target.id)));
      return order;
    } on ApiException catch (error) {
      state = state.copyWith(submitting: false, error: error.displayMessage);
      return null;
    } catch (error) {
      trace('add to order failed: $error');
      state = state.copyWith(submitting: false, error: 'تعذّرت إضافة الأصناف: ${cashierMessage(error)}');
      return null;
    }
  }

  // The device's figures are for the screen only: the server's order replaces them once it answers.
  Future<void> _adoptServerOrder(int id) async {
    try {
      final fresh = await OrdersRepository(ref.read(servicesProvider).api).get(id);
      if (!ref.mounted) return;
      state = state.copyWith(
        lastOrder: state.lastOrder?.id == id ? fresh : null,
        appendTo: state.appendTo?.id == id ? fresh : null,
      );
    } on ApiException catch (error) {
      trace('order $id refresh after upload failed: ${error.message}');
    }
  }

  Future<void> _adoptUploaded() async {
    final uuid = _offlineUuid;
    final order = state.lastOrder;
    if (uuid == null || order == null || !order.isOffline) return;
    final orderId = await ref.read(servicesProvider).sync.uploadedOrderId(uuid);
    if (orderId == null || !ref.mounted || state.lastOrder?.tempNumber != order.tempNumber) return;
    try {
      final fresh = await OrdersRepository(ref.read(servicesProvider).api).get(orderId);
      if (ref.mounted && state.lastOrder?.tempNumber == order.tempNumber) {
        state = state.copyWith(lastOrder: fresh);
      }
    } on ApiException catch (error) {
      trace('uploaded order $orderId refresh failed: ${error.message}');
    }
  }

  // Saved here with the till's own number and shown at once; the upload runs behind the cashier.
  Future<PosOrder?> _saveLocalFirst({
    required String uuid,
    required Map<String, dynamic> payload,
    required DeviceProfile profile,
  }) async {
    final services = ref.read(servicesProvider);
    final session = ref.read(sessionProvider);
    state = state.copyWith(submitting: true, clearMessages: true);
    try {
      final number = await services.sync.saveLocalOrder(
        uuid: uuid,
        payload: payload,
        profile: profile,
        userId: session.userId,
        userName: session.userName,
      );
      _offlineUuid = uuid;
      final order = _localOrder(number);
      state = state.copyWith(submitting: false, lastOrder: order);
      unawaited(services.sync.flush());
      return order;
    } catch (error) {
      trace('local order save failed: $error');
      state = state.copyWith(submitting: false, error: 'تعذّر حفظ الطلب على الجهاز: ${cashierMessage(error)}');
      return null;
    }
  }

  List<OrderLine> cartLines() => [
        for (final line in state.cart)
          OrderLine(
            id: 0,
            name: line.name,
            quantity: line.quantity,
            price: line.unitPrice + line.modifiersTotal,
            note: line.note,
            variationName: line.variationName,
            modifiers: [for (final m in line.modifiers) m.name],
            menuItemId: line.itemId,
          ),
      ];

  Future<PosOrder> _queueOffline({
    required String uuid,
    required Map<String, dynamic> payload,
  }) async {
    final services = ref.read(servicesProvider);
    final session = ref.read(sessionProvider);
    final tempNumber = await services.sync.nextOfflineNumber(
      session.machinePublicId ?? services.deviceId,
    );
    _offlineUuid = uuid;
    await services.sync.queueOfflineOrder(
      uuid: uuid,
      payload: payload,
      tempNumber: tempNumber,
      userId: session.userId,
      userName: session.userName,
      createdAt: DateTime.now(),
    );
    return _localOrder(tempNumber);
  }

  PosOrder _localOrder(String tempNumber) {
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
      // Kept so the receipt can be printed while the order is still only here.
      items: cartLines(),
      tempNumber: tempNumber,
      isOffline: true,
    );
  }

  /// The uuid of the last order saved on the device, so its payment travels
  /// with it in the same sync entry.
  String? _offlineUuid;

  /// Takes payment on an order that has not reached the server yet. The sync
  /// route records it right after creating the order, so the drawer and the
  /// reports see it once the internet is back.
  Future<PosOrder?> payOffline({
    required PosOrder order,
    required Money amount,
    required String method,
  }) async {
    final sync = ref.read(servicesProvider).sync;
    // Found on the device by the order's own number: the uuid held in memory is
    // gone after a restart, and returning null here dropped the payment without
    // a word to the cashier.
    final uuid = _offlineUuid ?? await sync.offlineUuidOf(tempNumber: order.tempNumber);
    if (uuid == null) {
      state = state.copyWith(
        error: 'تعذّر ربط الدفعة بالطلب على الجهاز. راجع الطلبات المحفوظة قبل ما تقفل الوردية.',
      );
      return null;
    }
    await sync.attachOfflinePayment(
      uuid: uuid,
      // One uuid per payment, like the online path: the sync route replays this
      // as a pay call and the server drops a repeat of the same uuid.
      payment: {'amount': amount.toApi(), 'method': method, 'uuid': _uuid.v4()},
    );
    final applied = amount.minor > order.total.minor ? order.total : amount;
    lastReceipt = (paid: applied, change: amount - applied, tableFreed: false, paymentId: null);
    return PosOrder(
      id: 0,
      orderNumber: order.orderNumber,
      status: applied.minor >= order.total.minor ? 'paid' : 'payment_due',
      orderStatus: order.orderStatus,
      total: order.total,
      amountPaid: applied,
      orderTypeName: order.orderTypeName,
      tableName: order.tableName,
      customerName: order.customerName,
      createdAt: order.createdAt,
      itemsCount: order.itemsCount,
      items: order.items,
      tempNumber: order.tempNumber,
      isOffline: true,
    );
  }

  /// The last payment as the server reported it: what it applied, the change it
  /// says is due, and whether the table was freed. The cashier's receipt panel
  /// reads these, never a local subtraction.
  ({Money paid, Money change, bool tableFreed, int? paymentId})? lastReceipt;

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
    final WriteResult result;
    try {
      result = await OrderActions(services.sync)
          .pay(orderId: orderId, amount: amount, method: method);
    } catch (error) {
      trace('payment failed: $error');
      state = state.copyWith(submitting: false, error: 'تعذّر تسجيل الدفعة: ${cashierMessage(error)}');
      return false;
    }
    switch (result.state) {
      case WriteState.sent:
        final reply = result.response ?? const <String, dynamic>{};
        final change = reply['change_due'];
        lastReceipt = (
          paid: Money.fromJson(reply['amount_paid'] ?? 0),
          change: Money.fromJson(change ?? 0),
          tableFreed: reply['table_freed'] == true,
          paymentId: asInt(reply['payment_id']),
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
          info: 'الدفعة محفوظة على الجهاز وستُرفع عند عودة الاتصال.',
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

// SUMMARY
// The sale in progress: menu, cart, order type, customer, table and discounts, sending the order and
// its payments to the server or the device queue, and the last payment as the server reported it.
