import '../../../core/json.dart';
import '../../../core/money.dart';

class DeliveryExecutive {
  const DeliveryExecutive({
    required this.id,
    required this.name,
    required this.phone,
    required this.status,
    this.deliveriesToday = 0,
    this.cashCollected = Money.zero,
  });

  final int id;
  final String name;
  final String phone;
  final String status;
  final int deliveriesToday;
  final Money cashCollected;

  bool get isAvailable => status.toLowerCase() == 'available';
  bool get isOnDelivery => status.toLowerCase() == 'on_delivery';

  String get statusLabel => switch (status.toLowerCase()) {
        'available' => 'متاح',
        'on_delivery' => 'في توصيلة',
        'inactive' => 'غير متاح',
        _ => status,
      };

  factory DeliveryExecutive.fromJson(Map<String, dynamic> json) => DeliveryExecutive(
        id: asInt(pick(json, ['id'])) ?? 0,
        name: asString(pick(json, ['name'])) ?? '',
        phone: asString(pick(json, ['phone'])) ?? '',
        status: (asString(pick(json, ['status'])) ?? 'available').toLowerCase(),
        deliveriesToday: asInt(pick(json, ['deliveries_today', 'orders_count'])) ?? 0,
        cashCollected: asMoney(pick(json, ['cash_collected', 'collected'])),
      );
}

class DeliveryPlatform {
  const DeliveryPlatform({required this.id, required this.name, this.logoUrl});

  final int id;
  final String name;
  final String? logoUrl;

  factory DeliveryPlatform.fromJson(Map<String, dynamic> json) => DeliveryPlatform(
        id: asInt(pick(json, ['id'])) ?? 0,
        name: asString(pick(json, ['name'])) ?? '',
        logoUrl: asString(pick(json, ['logo_url', 'logo'])),
      );
}

class DeliveryFee {
  const DeliveryFee({
    required this.available,
    required this.fee,
    this.distanceKm = 0,
    this.isFree = false,
    this.etaMin,
    this.etaMax,
    this.message,
  });

  final bool available;
  final Money fee;
  final double distanceKm;
  final bool isFree;
  final int? etaMin;
  final int? etaMax;
  final String? message;

  factory DeliveryFee.fromJson(Map<String, dynamic> json) => DeliveryFee(
        available: asBool(pick(json, ['available']), fallback: true),
        fee: asMoney(pick(json, ['fee', 'delivery_fee'])),
        distanceKm: (pick(json, ['distance']) as num?)?.toDouble() ?? 0,
        isFree: asBool(pick(json, ['is_free_delivery'])),
        etaMin: asInt(pick(json, ['eta_min'])),
        etaMax: asInt(pick(json, ['eta_max'])),
        message: asString(pick(json, ['message'])),
      );
}
