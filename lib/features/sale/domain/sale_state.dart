import '../../../core/money.dart';
import '../../catalog/domain/models.dart';
import '../../customers/domain/models.dart';
import '../../delivery/domain/models.dart';
import '../../floor/domain/models.dart';
import '../../orders/domain/models.dart';
import '../domain/cart.dart';

class SaleState {
  const SaleState({
    this.categories = const [],
    this.items = const [],
    this.categoryId,
    this.search = '',
    this.cart = const [],
    this.orderTypes = const [],
    this.orderType,
    this.table,
    this.pax = 1,
    this.customer,
    this.deliveryAddress,
    this.driver,
    this.discount = Money.zero,
    this.servicePercent = 0,
    this.taxPercent = 0,
    this.loading = false,
    this.submitting = false,
    this.offline = false,
    this.error,
    this.info,
    this.lastOrder,
    this.tables = const [],
    this.appendTo,
  });

  final List<ItemCategory> categories;
  final List<MenuItem> items;
  final int? categoryId;
  final String search;
  final List<CartLine> cart;
  final List<OrderType> orderTypes;
  final OrderType? orderType;
  final PosTable? table;
  final int pax;
  final Customer? customer;
  final String? deliveryAddress;
  final DeliveryExecutive? driver;
  final Money discount;
  final int servicePercent;
  final int taxPercent;
  final bool loading;
  final bool submitting;
  final bool offline;
  final String? error;
  final String? info;
  final PosOrder? lastOrder;
  final List<PosTable> tables;

  /// The table's open order the cart is being added to, instead of a new order.
  final PosOrder? appendTo;

  List<MenuItem> get visibleItems {
    final query = search.trim();
    return items.where((item) {
      final matchesCategory = categoryId == null || item.categoryId == categoryId;
      final matchesQuery = query.isEmpty || item.name.contains(query);
      return matchesCategory && matchesQuery && item.isAvailable;
    }).toList();
  }

  int get itemCount => cart.fold(0, (sum, line) => sum + line.quantity);

  CartTotals get totals {
    final subtotal = cart.fold(Money.zero, (sum, line) => sum + line.lineTotal);
    final discountAmount = discount > subtotal ? subtotal : discount;
    final base = subtotal - discountAmount;
    final service = base.percent(servicePercent * 100);
    final tax = (base + service).percent(taxPercent * 100);
    return CartTotals(
      subtotal: subtotal,
      discount: discountAmount,
      service: service,
      tax: tax,
      total: base + service + tax,
      servicePercent: servicePercent,
      taxPercent: taxPercent,
    );
  }

  bool get needsTable => orderType?.isDineIn ?? true;

  bool get isDelivery => orderType?.isDelivery ?? false;

  // Same as the dashboard POS: a dine-in order needs its table, a delivery order its customer, address and driver.
  String? get missingDetails {
    if (needsTable && table == null && appendTo == null) return 'اختر الطاولة أولًا.';
    if (!isDelivery) return null;
    if (customer == null || (deliveryAddress ?? '').trim().isEmpty) return 'أدخل بيانات العميل وعنوان التوصيل أولًا.';
    if (driver == null) return 'اختر عامل التوصيل أولًا.';
    return null;
  }

  SaleState copyWith({
    List<ItemCategory>? categories,
    List<MenuItem>? items,
    int? categoryId,
    bool clearCategory = false,
    String? search,
    List<CartLine>? cart,
    List<OrderType>? orderTypes,
    OrderType? orderType,
    PosTable? table,
    bool clearTable = false,
    int? pax,
    Customer? customer,
    String? deliveryAddress,
    DeliveryExecutive? driver,
    bool clearCustomer = false,
    Money? discount,
    int? servicePercent,
    int? taxPercent,
    bool? loading,
    bool? submitting,
    bool? offline,
    String? error,
    String? info,
    PosOrder? lastOrder,
    bool clearLastOrder = false,
    List<PosTable>? tables,
    PosOrder? appendTo,
    bool clearAppendTo = false,
    bool clearMessages = false,
  }) =>
      SaleState(
        categories: categories ?? this.categories,
        items: items ?? this.items,
        categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
        search: search ?? this.search,
        cart: cart ?? this.cart,
        orderTypes: orderTypes ?? this.orderTypes,
        orderType: orderType ?? this.orderType,
        table: clearTable ? null : (table ?? this.table),
        pax: pax ?? this.pax,
        customer: clearCustomer ? null : (customer ?? this.customer),
        deliveryAddress: clearCustomer ? null : (deliveryAddress ?? this.deliveryAddress),
        driver: clearCustomer ? null : (driver ?? this.driver),
        discount: discount ?? this.discount,
        servicePercent: servicePercent ?? this.servicePercent,
        taxPercent: taxPercent ?? this.taxPercent,
        loading: loading ?? this.loading,
        submitting: submitting ?? this.submitting,
        offline: offline ?? this.offline,
        error: clearMessages ? null : (error ?? this.error),
        info: clearMessages ? null : (info ?? this.info),
        lastOrder: clearLastOrder ? null : (lastOrder ?? this.lastOrder),
        tables: tables ?? this.tables,
        appendTo: clearAppendTo ? null : (appendTo ?? this.appendTo),
      );
}

/// The till. It owns the cart, the order type, the table and the customer, and
/// it is the only place that builds an order payload.
