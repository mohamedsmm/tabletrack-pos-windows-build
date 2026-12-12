import '../../../core/json.dart';

double? _price(Object? value) => value is num ? value.toDouble() : double.tryParse('${value ?? ''}');

class PayablePlan {
  const PayablePlan({
    required this.id,
    required this.name,
    required this.isCurrent,
    this.monthly,
    this.annual,
    this.lifetime,
  });

  final int id;
  final String name;
  final bool isCurrent;
  final double? monthly;
  final double? annual;
  final double? lifetime;

  bool get isLifetime => lifetime != null;

  double? priceFor({required bool annual}) => lifetime ?? (annual ? this.annual : monthly);

  /// Null when the plan cannot be paid by card: free, unpriced, or not in Egyptian pounds.
  static PayablePlan? fromJson(Map<String, dynamic> json) {
    if (asBool(json['is_free'])) return null;
    if ((asString(asMap(json['currency'])['code']) ?? '').toUpperCase() != 'EGP') return null;
    final lifetime = json['package_type'] == 'lifetime' ? _price(json['price']) : null;
    final monthly = _price(json['monthly_price']);
    final annual = _price(json['annual_price']);
    final priced = [lifetime, monthly, annual].any((price) => price != null && price > 0);
    if (!priced) return null;
    return PayablePlan(
      id: asInt(json['id']) ?? 0,
      name: asString(json['name']) ?? '',
      isCurrent: asBool(json['is_current']),
      monthly: monthly != null && monthly > 0 ? monthly : null,
      annual: annual != null && annual > 0 ? annual : null,
      lifetime: lifetime != null && lifetime > 0 ? lifetime : null,
    );
  }
}

class CardSession {
  const CardSession({
    required this.paymentId,
    required this.amount,
    required this.sessionId,
    required this.callbackUrl,
    required this.returnUrl,
    required this.host,
    required this.publicKey,
    required this.apiPassword,
  });

  final int paymentId;
  final double amount;
  final String sessionId;
  final String callbackUrl;
  final String returnUrl;
  final String host;
  final String publicKey;
  final String apiPassword;

  factory CardSession.fromJson(Map<String, dynamic> json) {
    final gateway = asMap(json['gateway']);
    return CardSession(
      paymentId: asInt(json['payment_id']) ?? 0,
      amount: _price(json['amount']) ?? 0,
      sessionId: asString(json['session_id']) ?? '',
      callbackUrl: asString(json['callback_url']) ?? '',
      returnUrl: asString(json['return_url']) ?? '',
      host: asString(gateway['host']) ?? '',
      publicKey: asString(gateway['public_key']) ?? '',
      apiPassword: asString(gateway['api_password']) ?? '',
    );
  }
}

class CardDetails {
  const CardDetails({
    required this.number,
    required this.month,
    required this.year,
    required this.cvv,
    required this.holder,
  });

  final String number;
  final int month;
  final int year;
  final String cvv;
  final String holder;

  Map<String, Object?> toGeidea() => {
        'cardNumber': number,
        'cardholderName': holder,
        'cvv': cvv,
        'expiryDate': {'month': month, 'year': year},
      };
}

class BankChallenge {
  const BankChallenge({required this.orderId, required this.threeDSecureId, required this.html});

  final String orderId;
  final String threeDSecureId;
  final String html;
}

// SUMMARY
// Data for paying a plan by card: the plans that can be paid in Egyptian pounds with their monthly,
// yearly or one-time price, the card session the server opens, the card as typed, and the bank's
// confirmation page Geidea returns before the charge.
