import '../../../core/json.dart';
import '../../../core/money.dart';

class OrderType {
  const OrderType({
    required this.id,
    required this.slug,
    required this.name,
    this.type,
  });

  final int id;
  final String slug;
  final String name;
  final String? type;

  factory OrderType.fromJson(Map<String, dynamic> json) => OrderType(
    id: asInt(pick(json, ['id', 'order_type_id'])) ?? 0,
    slug: (asString(pick(json, ['slug', 'type'])) ?? '').toLowerCase(),
    name: localizedName(json, ['order_type_name', 'name', 'title']),
    type: asString(pick(json, ['type'])),
  );

  // The server's own kind (dine_in, delivery, pickup); a restaurant's custom type keeps one of these under its own slug.
  String get _kind => (type?.isNotEmpty ?? false) ? type!.toLowerCase() : slug;

  static const _builtInSlugs = {'dine_in', 'delivery', 'pickup', ''};

  /// The till shows the design's Arabic for the three built-in types, and a
  /// custom type under the name the restaurant gave it.
  String get arabicName {
    if (!_builtInSlugs.contains(slug) && name.isNotEmpty) return name;
    if (isDelivery) return 'توصيل';
    if (isTakeAway) return 'تيك أواي';
    return 'صالة';
  }

  bool get isDineIn => _kind.contains('dine');
  bool get isDelivery => _kind.contains('delivery');
  bool get isTakeAway => _kind.contains('pickup') || _kind.contains('take') || _kind.contains('away');

  // Order on the till: صالة, تيك أواي, توصيل, as the design lays them, whatever order the server lists them in.
  int get sortRank => isDineIn ? 0 : (isTakeAway ? 1 : (isDelivery ? 2 : 3));
}

class OperationalShift {
  const OperationalShift({required this.id, required this.name, required this.start, required this.end});

  factory OperationalShift.fromJson(Map<String, dynamic> json) => OperationalShift(
    id: asInt(json['id']) ?? 0,
    name: asString(json['name']) ?? '',
    start: asString(json['start']) ?? '',
    end: asString(json['end']) ?? '',
  );

  final int id;
  final String name;
  final String start;
  final String end;

  String get label => '${name.isEmpty ? 'وردية' : name} · $start–$end';
}

class OrderLine {
  const OrderLine({
    required this.id,
    required this.name,
    required this.quantity,
    required this.price,
    this.note,
    this.variationName,
    this.modifiers = const [],
    this.menuItemId,
  });

  final int id;
  final String name;
  final int quantity;
  final int? menuItemId;
  final Money price;
  final String? note;
  final String? variationName;
  final List<String> modifiers;

  Money get total => price * quantity;

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    id: asInt(pick(json, ['id', 'order_item_id'])) ?? 0,
    name: localizedName(json, ['item_name', 'name', 'menu_item_name']),
    quantity: asInt(pick(json, ['quantity', 'qty'])) ?? 1,
    price: asMoney(pick(json, ['price', 'amount', 'unit_price'])),
    note: asString(pick(json, ['note', 'notes'])),
    variationName: asString(pick(json, ['variation_name', 'variation'])),
    modifiers: asMapList(pick(json, ['modifiers', 'modifier_options']))
        .map((m) => asString(pick(m, ['name', 'modifier_name'])) ?? '')
        .where((e) => e.isNotEmpty)
        .toList(),
    menuItemId: asInt(pick(json, ['menu_item_id', 'item_id'])),
  );
}

String paymentMethodLabel(String method) => switch (method.toLowerCase()) {
  'cash' => 'نقدًا',
  'card' => 'بطاقة',
  'online' || 'wallet' => 'محفظة إلكترونية',
  'instapay' => 'إنستاباي',
  _ => method,
};

class OrderPayment {
  const OrderPayment({
    required this.id,
    required this.amount,
    required this.method,
    this.refunded = false,
    this.paidAt,
  });

  final int id;
  final Money amount;
  final String method;
  final bool refunded;
  final DateTime? paidAt;

  String get methodLabel => paymentMethodLabel(method);

  factory OrderPayment.fromJson(Map<String, dynamic> json) => OrderPayment(
    id: asInt(pick(json, ['id', 'payment_id'])) ?? 0,
    amount: asMoney(pick(json, ['amount', 'paid_amount'])),
    method: asString(pick(json, ['method', 'payment_method'])) ?? 'cash',
    refunded: asBool(pick(json, ['refunded', 'is_refunded'])),
    paidAt: asDate(pick(json, ['paid_at', 'created_at', 'date'])),
  );
}

class PosOrder {
  const PosOrder({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.orderStatus,
    required this.total,
    required this.amountPaid,
    this.orderTypeName,
    this.orderTypeSlug,
    this.tableName,
    this.tableId,
    this.customerName,
    this.customerPhone,
    this.createdAt,
    this.itemsCount = 0,
    this.items = const [],
    this.payments = const [],
    this.deliveryStatus,
    this.deliveryAddress,
    this.note,
    this.tempNumber,
    this.isOffline = false,
    this.kotIds = const [],
    this.source,
    this.pax = 1,
    this.cashierName,
    this.moneyStatus = '',
    this.serviceStatus = '',
    this.moneyAllowedNext = const [],
    this.serviceAllowedNext = const [],
    this.amountLabel = '',
    this.subTotal,
    this.discount,
    this.taxTotal,
    this.chargesTotal,
    this.deliveryFee,
    this.grandTotal,
  });

  final int id;
  final String orderNumber;
  final String status;
  final String orderStatus;
  final Money total;
  final Money amountPaid;
  final String? orderTypeName;
  final String? orderTypeSlug;
  final String? tableName;
  final int? tableId;
  final String? customerName;
  final String? customerPhone;
  final DateTime? createdAt;
  final int itemsCount;
  final List<OrderLine> items;
  final List<OrderPayment> payments;
  final String? deliveryStatus;
  final String? deliveryAddress;
  final String? note;
  final String? tempNumber;
  final bool isOffline;
  final List<int> kotIds;
  final String? source;
  final int pax;
  final String? cashierName;

  /// The two status axes the server drives. Buttons come from the allowed-next
  /// lists; nothing here decides a transition on its own.
  final String moneyStatus;
  final String serviceStatus;
  final List<String> moneyAllowedNext;
  final List<String> serviceAllowedNext;

  /// The only display string the server sends for money.
  final String amountLabel;

  /// `cart.summary`, authoritative for every total.
  final Money? subTotal;
  final Money? discount;
  final Money? taxTotal;
  final Money? chargesTotal;
  final Money? deliveryFee;
  final Money? grandTotal;

  // TableTrack refuses item changes on these.
  bool get isClosed => const {'paid', 'canceled', 'cancelled'}.contains(moneyStatus.toLowerCase());

  bool canMoney(String action) => moneyAllowedNext.contains(action);
  bool canService(String action) => serviceAllowedNext.contains(action);

  // How far the service has gone: 0 new, 1 confirmed, 2 preparing, 3 ready, 4 handed over, 5 completed.
  int get serviceStep => switch (serviceStatus.toLowerCase()) {
    'placed' || 'draft' || '' => 0,
    'confirmed' => 1,
    'preparing' => 2,
    'food_ready' || 'ready_for_pickup' => 3,
    'completed' => 5,
    'cancelled' || 'canceled' => 0,
    _ => 4,
  };

  // The forward move the server allows next. Completing is offered only once paid, since it closes the order and frees the table.
  String? get nextService {
    const forward = [
      'food_ready',
      'served',
      'ready_for_pickup',
      'picked_up',
      'out_for_delivery',
      'delivered',
      'completed',
    ];
    for (final status in forward) {
      if (!serviceAllowedNext.contains(status)) continue;
      if (status == 'completed' && moneyStatus.toLowerCase() != 'paid') continue;
      return status;
    }
    return null;
  }

  String get nextServiceLabel => switch (nextService) {
    'food_ready' => 'الطلب جاهز',
    'served' => 'تم التقديم',
    'ready_for_pickup' => 'جاهز للاستلام',
    'picked_up' => 'تم الاستلام',
    'out_for_delivery' => 'خرج للتوصيل',
    'delivered' => 'تم التوصيل',
    'completed' => 'إنهاء الطلب',
    _ => '',
  };

  String get moneyStatusLabel => switch (moneyStatus.toLowerCase()) {
    'draft' => 'مسودة',
    'kot' => 'في المطبخ',
    'billed' => 'تمت الفاتورة',
    'payment_due' => 'مستحق الدفع',
    'partially_paid' => 'مدفوع جزئيًا',
    'paid' => 'مدفوع',
    'canceled' || 'cancelled' => 'ملغي',
    _ => moneyStatus,
  };

  String get serviceStatusLabel => switch (serviceStatus.toLowerCase()) {
    'placed' => 'تم الاستلام',
    'confirmed' => 'مؤكد',
    'preparing' => 'قيد التحضير',
    'food_ready' => 'الأكل جاهز',
    'ready_for_pickup' => 'جاهز للاستلام',
    'picked_up' => 'تم الاستلام',
    'out_for_delivery' => 'في الطريق',
    'reached_destination' => 'وصل',
    'served' => 'تم التقديم',
    'delivered' => 'تم التوصيل',
    'cancelled' || 'canceled' => 'ملغي',
    'completed' => 'مكتمل',
    _ => serviceStatus,
  };

  /// Orders that came from the online menu or a delivery platform arrive as
  /// `placed` and wait for the cashier to accept them.
  /// The server names order types in English ("Dine In", "Pickup"); the till
  /// shows Arabic, resolved from the slug so it never depends on the server's
  /// display language.
  String get orderTypeLabel {
    final key = (orderTypeSlug ?? '').toLowerCase();
    final name = orderTypeName ?? '';
    final lower = name.toLowerCase();
    if (key.contains('delivery') || lower.contains('delivery')) return 'توصيل';
    if (key.contains('dine') || lower.contains('dine')) return 'صالة';
    if (key.contains('pickup') ||
        key.contains('take') ||
        lower.contains('pickup')) {
      return 'تيك أواي';
    }
    if (name.contains('صالة') || name.contains('توصيل') || name.contains('تيك')) {
      return name;
    }
    return 'صالة';
  }

  bool get isOnline {
    final value = (source ?? '').toLowerCase();
    return value.contains('online') ||
        value.contains('app') ||
        value.contains('platform') ||
        value.contains('web');
  }

  Money get balance => total - amountPaid;
  bool get isPaid => status.toLowerCase() == 'paid' || amountPaid >= total;

  String get statusLabel => switch (status.toLowerCase()) {
    'open' => 'مفتوح',
    'running' => 'جارٍ',
    'draft' => 'مسودة',
    'placed' => 'جديد',
    'confirmed' => 'مؤكد',
    'kot' => 'قيد التحضير',
    'ready' => 'جاهز',
    'billed' => 'بانتظار الدفع',
    'paid' => 'مدفوع',
    'payment_due' => 'دفع عند الاستلام',
    'partially_paid' => 'مدفوع جزئيًا',
    'preparing' => 'قيد التحضير',
    'food_ready' => 'الأكل جاهز',
    'ready_for_pickup' => 'جاهز للاستلام',
    'picked_up' => 'تم الاستلام',
    'out_for_delivery' => 'في الطريق',
    'reached_destination' => 'وصل',
    'served' => 'تم التقديم',
    'delivered' => 'تم التوصيل',
    'completed' => 'مكتمل',
    'canceled' || 'cancelled' => 'ملغي',
    'refunded' => 'مرتجع',
    // Never print the server's English status at the till.
    _ => 'حالة أخرى',
  };

  String get displayNumber =>
      tempNumber ?? (orderNumber.isEmpty ? '#$id' : orderNumber);

  factory PosOrder.fromJson(Map<String, dynamic> json) {
    // `POST /pos/orders` answers {success, message, order:{...}, cart:{summary}}
    // while list rows are flat. Read the nested order when it is there.
    final order = asMap(json['order']);
    // `GET /pos/orders/{id}` sends the order twice: a nested `order` block plus
    // the same fields at the top level next to `financials`, `items` and the
    // allowed-next lists. Merge both, with the top level winning, so a field
    // that only one of them carries is still read.
    final src = <String, dynamic>{...order, ...json}..remove('order');
    final summary = asMap(asMap(json['cart'])['summary']);
    // `GET /pos/orders/{id}` answers the same figures under `financials`, so
    // read whichever the route sent and prefer the cart summary when both are
    // present.
    final financials = asMap(src['financials']).isNotEmpty
        ? asMap(src['financials'])
        : asMap(json['financials']);
    final orderId = asInt(pick(src, ['id', 'order_id'])) ?? 0;

    Money? optionalMoney(Object? value) =>
        value == null ? null : asMoney(value);

    return PosOrder(
      id: orderId,
      // The till's own number (K1-0042) is the one the customer holds, so it wins when the order has one.
      orderNumber:
          asString(
            pick(src, ['device_number', 'formatted_order_number', 'order_number', 'number']),
          ) ??
          '',
      status: (asString(pick(src, ['status'])) ?? 'placed').toLowerCase(),
      orderStatus: (asString(pick(src, ['order_status'])) ?? '').toLowerCase(),
      moneyStatus: (asString(pick(src, ['money_status'])) ?? '').toLowerCase(),
      serviceStatus: (asString(pick(src, ['service_status'])) ?? '')
          .toLowerCase(),
      moneyAllowedNext:
          (pick(src, ['money_allowed_next']) as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      serviceAllowedNext:
          (pick(src, ['service_allowed_next']) as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      amountLabel:
          asString(pick(src, ['amount_label'])) ??
          asString(asMap(src['payment'])['amount_label']) ??
          '',
      subTotal:
          optionalMoney(summary['sub_total']) ??
          optionalMoney(financials['sub_total']),
      discount:
          optionalMoney(summary['discount_amount']) ??
          optionalMoney(financials['discount_amount']),
      taxTotal:
          optionalMoney(summary['tax_total']) ??
          optionalMoney(financials['tax_total']),
      chargesTotal:
          optionalMoney(summary['charges_total']) ??
          optionalMoney(financials['charges_total']),
      deliveryFee:
          optionalMoney(summary['delivery_fee']) ??
          optionalMoney(financials['delivery_fee']),
      grandTotal:
          optionalMoney(summary['grand_total']) ??
          optionalMoney(financials['total']),
      total:
          optionalMoney(summary['grand_total']) ??
          optionalMoney(financials['total']) ??
          asMoney(pick(src, ['total', 'total_amount', 'grand_total'])),
      amountPaid: asMoney(
        pick(src, ['amount_paid', 'paid_amount']) ?? financials['amount_paid'],
      ),
      orderTypeName:
          asString(pick(src, ['order_type_name'])) ??
          asString(asMap(src['order_type_meta'])['order_type_name']) ??
          asString(pick(src, ['order_type'])),
      orderTypeSlug:
          asString(pick(src, ['order_type_slug'])) ??
          asString(asMap(src['order_type_meta'])['slug']) ??
          asString(pick(src, ['type'])) ??
          (src['order_type'] is String ? src['order_type'] as String : null),
      tableName:
          asString(pick(src, ['table_name', 'table_code'])) ??
          asString(pick(asMap(src['table']), ['table_name', 'table_code'])),
      tableId: asInt(pick(src, ['table_id'])),
      customerName: asString(
        pick(src, ['customer_name']) ?? asMap(src['customer'])['name'],
      ),
      customerPhone: asString(
        pick(src, ['customer_phone']) ?? asMap(src['customer'])['phone'],
      ),
      createdAt: asDate(pick(src, ['created_at', 'date', 'ordered_at'])),
      itemsCount:
          asInt(pick(src, ['items_count', 'total_items'])) ??
          asMapList(pick(src, ['items', 'order_items'])).length,
      items: asMapList(pick(src, ['items', 'order_items']))
          .map(OrderLine.fromJson)
          .toList(),
      payments: asMapList(pick(src, ['payments', 'order_payments']))
          .map(OrderPayment.fromJson)
          .toList(),
      deliveryStatus: asString(pick(src, ['delivery_status'])),
      deliveryAddress: asString(pick(src, ['delivery_address'])),
      note: asString(pick(src, ['note', 'order_note', 'instructions'])),
      kotIds:
          (pick(json, ['kot_ids']) as List?)
              ?.map((e) => asInt(e) ?? 0)
              .toList() ??
          const [],
      source: asString(pick(src, ['order_from', 'source', 'channel'])),
      pax: asInt(pick(src, ['pax', 'guests', 'persons'])) ?? 1,
      cashierName: asString(
        pick(src, ['cashier_name', 'created_by_name', 'user_name']),
      ),
    );
  }

  PosOrder withAddedLines(List<OrderLine> added, Money addedTotal) => PosOrder(
    id: id,
    orderNumber: orderNumber,
    status: status,
    orderStatus: orderStatus,
    total: total + addedTotal,
    amountPaid: amountPaid,
    orderTypeName: orderTypeName,
    orderTypeSlug: orderTypeSlug,
    tableName: tableName,
    tableId: tableId,
    customerName: customerName,
    customerPhone: customerPhone,
    createdAt: createdAt,
    itemsCount: itemsCount + added.length,
    items: [...items, ...added],
    payments: payments,
    deliveryStatus: deliveryStatus,
    deliveryAddress: deliveryAddress,
    note: note,
    kotIds: kotIds,
    source: source,
    pax: pax,
    cashierName: cashierName,
    moneyStatus: moneyStatus,
    serviceStatus: serviceStatus,
    moneyAllowedNext: moneyAllowedNext,
    serviceAllowedNext: serviceAllowedNext,
  );

  PosOrder asOffline(String temp) => PosOrder(
    id: id,
    orderNumber: orderNumber,
    status: status,
    orderStatus: orderStatus,
    total: total,
    amountPaid: amountPaid,
    orderTypeName: orderTypeName,
    orderTypeSlug: orderTypeSlug,
    tableName: tableName,
    customerName: customerName,
    customerPhone: customerPhone,
    createdAt: createdAt,
    itemsCount: itemsCount,
    items: items,
    payments: payments,
    deliveryStatus: deliveryStatus,
    deliveryAddress: deliveryAddress,
    note: note,
    tempNumber: temp,
    isOffline: true,
    kotIds: kotIds,
    source: source,
    pax: pax,
    cashierName: cashierName,
  );
}

// SUMMARY
// Order data at the till: order types, lines, payments with their Arabic method names, and the order
// itself with its totals, statuses and customer, read from every shape the server sends.
