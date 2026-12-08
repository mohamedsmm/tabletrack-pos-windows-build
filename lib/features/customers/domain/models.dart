import '../../../core/json.dart';
import '../../../core/money.dart';

class CustomerAddress {
  const CustomerAddress({required this.id, required this.label, required this.address, this.isDefault = false});

  final int id;
  final String label;
  final String address;
  final bool isDefault;

  factory CustomerAddress.fromJson(Map<String, dynamic> json) => CustomerAddress(
        id: asInt(pick(json, ['id'])) ?? 0,
        label: asString(pick(json, ['label', 'title', 'name'])) ?? 'العنوان',
        address: asString(pick(json, ['address', 'delivery_address', 'details'])) ?? '',
        isDefault: asBool(pick(json, ['is_default', 'default'])),
      );
}

class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.ordersCount = 0,
    this.totalSpent = Money.zero,
    this.due = Money.zero,
    this.lastOrderAt,
    this.addresses = const [],
    this.found = true,
  });

  final int id;
  final String name;
  final String phone;
  final String? email;
  final int ordersCount;
  final Money totalSpent;
  final Money due;
  final DateTime? lastOrderAt;
  final List<CustomerAddress> addresses;
  final bool found;

  String get initial => name.isEmpty ? '؟' : name.substring(0, 1);

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
        id: asInt(pick(json, ['id', 'customer_id'])) ?? 0,
        name: asString(pick(json, ['name', 'customer_name'])) ?? 'بدون اسم',
        phone: asString(pick(json, ['phone', 'customer_phone'])) ?? '',
        email: asString(pick(json, ['email'])),
        ordersCount: asInt(pick(json, ['orders_count', 'total_orders'])) ?? 0,
        totalSpent: asMoney(pick(json, ['total_spent', 'total_sales'])),
        due: asMoney(pick(json, ['due', 'due_amount', 'balance'])),
        lastOrderAt: asDate(pick(json, ['last_order_at', 'last_order_date'])),
        addresses: asMapList(pick(json, ['addresses', 'customer_addresses']))
            .map(CustomerAddress.fromJson)
            .toList(),
        found: asBool(pick(json, ['found']), fallback: true),
      );
}
