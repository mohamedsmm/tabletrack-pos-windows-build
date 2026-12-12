import '../../../core/json.dart';
import '../../../core/money.dart';

class PlatformLink {
  const PlatformLink({
    required this.id,
    required this.provider,
    required this.storeName,
    required this.storeDelivers,
    required this.isActive,
    this.lastReceivedAt,
  });

  final int id;
  final String provider;
  final String storeName;
  final bool storeDelivers;
  final bool isActive;
  final DateTime? lastReceivedAt;

  String get providerName => platformName(provider);

  factory PlatformLink.fromJson(Map<String, dynamic> json) => PlatformLink(
        id: asInt(json['id']) ?? 0,
        provider: asString(json['provider']) ?? '',
        storeName: asString(json['store_name']) ?? '',
        storeDelivers: asBool(json['store_delivers']),
        isActive: asBool(json['is_active']),
        lastReceivedAt: asDate(json['last_received_at']),
      );
}

class PlatformOrderLine {
  const PlatformOrderLine({
    required this.itemId,
    required this.name,
    required this.quantity,
    required this.price,
    this.extras,
  });

  final String itemId;
  final String name;
  final int quantity;
  final Money price;
  final String? extras;

  factory PlatformOrderLine.fromJson(Map<String, dynamic> json) {
    final extras = <String>[
      for (final variation in asMapList(json['variations']))
        '${asString(variation['name']) ?? ''}: ${_labels(variation['values'])}',
      for (final addOn in asMapList(json['add_ons']))
        '+ ${asInt(addOn['quantity']) ?? 1} ${asString(addOn['name']) ?? ''}',
    ];
    return PlatformOrderLine(
      itemId: asString(json['item_id']) ?? '',
      name: asString(json['name']) ?? '',
      quantity: asInt(json['quantity']) ?? 1,
      price: asMoney(json['price']),
      extras: extras.isEmpty ? null : extras.join(' · '),
    );
  }

  static String _labels(Object? values) {
    final labels = values is Map ? values['label'] : null;
    return labels is List ? labels.join('، ') : '';
  }
}

class PlatformOrder {
  const PlatformOrder({
    required this.id,
    required this.provider,
    required this.externalId,
    required this.status,
    required this.orderType,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.deliveredBy,
    required this.total,
    required this.customerName,
    required this.lines,
    required this.unmappedItemIds,
    this.orderId,
    this.customerPhone,
    this.address,
    this.note,
    this.courierName,
    this.receivedAt,
    this.processingMinutes,
  });

  final int id;
  final String provider;
  final String externalId;
  final String status;
  final String orderType;
  final String paymentMethod;
  final String paymentStatus;
  final String? deliveredBy;
  final Money total;
  final String customerName;
  final List<PlatformOrderLine> lines;
  final Set<String> unmappedItemIds;
  final int? orderId;
  final String? customerPhone;
  final String? address;
  final String? note;
  final String? courierName;
  final DateTime? receivedAt;
  final int? processingMinutes;

  String get providerName => platformName(provider);
  bool get isPickup => orderType == 'take_away';
  bool get storeDelivers => deliveredBy == 'store';
  bool get hasUnmapped => unmappedItemIds.isNotEmpty;
  // Twista lets a store turn an order down only before anyone has accepted it.
  bool get canReject => status == 'pending';
  int get itemsCount => lines.fold(0, (sum, line) => sum + line.quantity);

  // Only cash the restaurant takes itself goes into the drawer; the platform holds the rest.
  bool get cashToDrawer =>
      paymentMethod == 'cash_on_delivery' && paymentStatus != 'paid' && (storeDelivers || isPickup);

  PlatformLane get lane => switch (status) {
        // Orders paid online reach the store already confirmed, and still wait for it to accept them.
        'pending' || 'accepted' || 'confirmed' => PlatformLane.incoming,
        'processing' => PlatformLane.kitchen,
        'handover' => PlatformLane.ready,
        'delivered' || 'canceled' || 'refunded' || 'failed' || 'refund_requested' => PlatformLane.done,
        _ => PlatformLane.out,
      };

  String get paymentLabel {
    if (cashToDrawer) return isPickup ? 'كاش عند الاستلام · يدخل الدرج' : 'كاش مع مندوب المطعم · يدخل الدرج';
    if (paymentStatus == 'paid') return 'مدفوع أونلاين للمنصة';
    return 'يحصّله مندوب المنصة';
  }

  String get deliveryLabel {
    if (isPickup) return 'استلام من المطعم';
    if (storeDelivers) return 'يوصّله مندوب المطعم';
    return courierName != null ? 'مع $courierName' : 'مندوب ${platformName(provider)}';
  }

  factory PlatformOrder.fromJson(Map<String, dynamic> json) {
    final details = asMap(json['details']);
    final customer = asMap(details['customer']);
    final address = asMap(customer['address']);
    final courier = asMap(details['delivery_man']);
    return PlatformOrder(
      id: asInt(json['id']) ?? 0,
      provider: asString(json['provider']) ?? '',
      externalId: asString(json['external_id']) ?? '',
      status: asString(json['status']) ?? '',
      orderType: asString(json['order_type']) ?? 'delivery',
      paymentMethod: asString(json['payment_method']) ?? '',
      paymentStatus: asString(json['payment_status']) ?? '',
      deliveredBy: asString(json['delivered_by']),
      total: asMoney(json['total']),
      customerName: asString(customer['name']) ?? '',
      customerPhone: asString(customer['phone']),
      address: asString(address['text']),
      note: asString(details['note']),
      courierName: asString(courier['name']),
      lines: asMapList(details['items']).map(PlatformOrderLine.fromJson).toList(),
      unmappedItemIds: {for (final id in (json['unmapped_item_ids'] as List? ?? const [])) id.toString()},
      orderId: asInt(json['order_id']),
      receivedAt: asDate(json['received_at']),
      processingMinutes: asInt(details['processing_time']),
    );
  }
}

enum PlatformLane { incoming, kitchen, ready, out, done }

class PlatformItem {
  const PlatformItem({
    required this.remoteId,
    required this.name,
    required this.price,
    required this.available,
    this.menuItemId,
    this.variationId,
  });

  final String remoteId;
  final String name;
  final Money price;
  final bool available;
  final int? menuItemId;
  final int? variationId;

  factory PlatformItem.fromJson(Map<String, dynamic> json) => PlatformItem(
        remoteId: asString(json['remote_item_id']) ?? '',
        name: asString(json['name']) ?? '',
        price: asMoney(json['price']),
        available: asBool(json['available'], fallback: true),
        menuItemId: asInt(json['menu_item_id']),
        variationId: asInt(json['menu_item_variation_id']),
      );
}

String platformName(String provider) => switch (provider) {
      'twista' => 'تويستا',
      'talabat' => 'طلبات',
      _ => provider,
    };

// SUMMARY
// Delivery-platform data for the till: a branch's link to a platform store, the orders the platform sent with their
// lines, payment and who delivers, which lane each order sits in, and the platform's menu items with their link to ours.
