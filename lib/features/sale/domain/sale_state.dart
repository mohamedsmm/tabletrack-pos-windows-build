import '../../../core/money.dart';
import '../../catalog/domain/models.dart';
import '../../customers/domain/models.dart';
import '../../delivery/domain/models.dart';
import '../../floor/domain/models.dart';
import '../../orders/domain/models.dart';
import '../../staff/domain/models.dart';
import '../../taxes/domain/models.dart';
import '../../taxes/domain/order_pricing.dart';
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
    this.discountPercent = 0,
    this.orderNote = '',
    this.waiter,
    this.deliveryFee = Money.zero,
    this.pricing = TaxSettings.none,
    this.loading = false,
    this.submitting = false,
    this.offline = false,
    this.error,
    this.info,
    this.approvalRequired = false,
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
  // Above zero the discount is this share of the subtotal, worked out the way the server does.
  final int discountPercent;
  final String orderNote;
  final StaffMember? waiter;
  final Money deliveryFee;
  final TaxSettings pricing;
  final bool loading;
  final bool submitting;
  final bool offline;
  final String? error;
  final String? info;

  /// The last refusal was a manager approval, so the screen can offer the owner
  /// request or the manager PIN instead of only showing the message.
  final bool approvalRequired;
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
    final fee = isDelivery ? deliveryFee : Money.zero;
    final price = priceOrder(
      pricing,
      subtotal: subtotal,
      discount: discountPercent > 0 ? subtotal.percent(discountPercent * 100) : discount,
      orderType: orderType?.slug ?? '',
      deliveryFee: fee,
      lines: [for (final line in cart) (amount: line.lineTotal, quantity: line.quantity, taxPercent: line.taxPercent)],
    );
    return CartTotals(
      subtotal: subtotal,
      discount: price.discount,
      service: price.charges,
      tax: price.tax,
      total: price.total,
      deliveryFee: fee,
      taxIncluded: pricing.inclusive,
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
    int? discountPercent,
    String? orderNote,
    StaffMember? waiter,
    bool clearWaiter = false,
    Money? deliveryFee,
    TaxSettings? pricing,
    bool? loading,
    bool? submitting,
    bool? offline,
    String? error,
    String? info,
    bool? approvalRequired,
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
        discountPercent: discountPercent ?? this.discountPercent,
        orderNote: orderNote ?? this.orderNote,
        waiter: clearWaiter ? null : (waiter ?? this.waiter),
        deliveryFee: clearCustomer ? Money.zero : (deliveryFee ?? this.deliveryFee),
        pricing: pricing ?? this.pricing,
        loading: loading ?? this.loading,
        submitting: submitting ?? this.submitting,
        offline: offline ?? this.offline,
        error: clearMessages ? null : (error ?? this.error),
        info: clearMessages ? null : (info ?? this.info),
        approvalRequired: clearMessages ? false : (approvalRequired ?? this.approvalRequired),
        lastOrder: clearLastOrder ? null : (lastOrder ?? this.lastOrder),
        tables: tables ?? this.tables,
        appendTo: clearAppendTo ? null : (appendTo ?? this.appendTo),
      );
}

/// The till. It owns the cart, the order type, the table and the customer, and
/// it is the only place that builds an order payload.
