import '../../../core/money.dart';
import '../../catalog/domain/models.dart';
import '../../customers/domain/models.dart';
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
    this.discount = Money.zero,
    this.servicePercent = 12,
    this.taxPercent = 14,
    this.loading = false,
    this.submitting = false,
    this.offline = false,
    this.error,
    this.info,
    this.approvalRequired = false,
    this.lastOrder,
    this.tables = const [],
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
  final Money discount;
  final int servicePercent;
  final int taxPercent;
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
    bool clearCustomer = false,
    Money? discount,
    int? servicePercent,
    int? taxPercent,
    bool? loading,
    bool? submitting,
    bool? offline,
    String? error,
    String? info,
    bool? approvalRequired,
    PosOrder? lastOrder,
    List<PosTable>? tables,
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
        discount: discount ?? this.discount,
        servicePercent: servicePercent ?? this.servicePercent,
        taxPercent: taxPercent ?? this.taxPercent,
        loading: loading ?? this.loading,
        submitting: submitting ?? this.submitting,
        offline: offline ?? this.offline,
        error: clearMessages ? null : (error ?? this.error),
        info: clearMessages ? null : (info ?? this.info),
        approvalRequired: clearMessages ? false : (approvalRequired ?? this.approvalRequired),
        lastOrder: lastOrder ?? this.lastOrder,
        tables: tables ?? this.tables,
      );
}

/// The till. It owns the cart, the order type, the table and the customer, and
/// it is the only place that builds an order payload.
