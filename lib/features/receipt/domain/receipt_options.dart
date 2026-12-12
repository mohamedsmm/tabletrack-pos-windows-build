import '../../../core/json.dart';

List<Object?> _list(Object? value) => value is List ? value : const [];

enum ReceiptQr { none, menu, payment }

class ReceiptCoupon {
  const ReceiptCoupon({required this.code, required this.percent, required this.days, this.minOrder});

  final String code;
  final int percent;
  final int days;
  final double? minOrder;

  static ReceiptCoupon? fromJson(Object? value) {
    final json = asMap(value);
    final code = asString(json['code']) ?? '';
    final percent = asInt(json['percent']) ?? 0;
    if (code.isEmpty || percent <= 0) return null;
    final minOrder = json['min_order'];
    return ReceiptCoupon(
      code: code,
      percent: percent,
      days: asInt(json['days']) ?? 7,
      minOrder: minOrder is num ? minOrder.toDouble() : double.tryParse('${minOrder ?? ''}'),
    );
  }

  Map<String, Object?> toJson() => {'code': code, 'percent': percent, 'days': days, 'min_order': minOrder};
}

class ReceiptLoyalty {
  const ReceiptLoyalty({required this.goal, required this.reward});

  final int goal;
  final String reward;

  static ReceiptLoyalty? fromJson(Object? value) {
    final json = asMap(value);
    final goal = asInt(json['goal']) ?? 0;
    final reward = asString(json['reward']) ?? '';
    if (goal < 2 || reward.isEmpty) return null;
    return ReceiptLoyalty(goal: goal, reward: reward);
  }

  Map<String, Object?> toJson() => {'goal': goal, 'reward': reward};
}

class ReceiptOptions {
  const ReceiptOptions([this.json = const {}]);

  final Map<String, dynamic> json;

  // The dashboard's switches, sent back unchanged when the till edits them.
  static const flags = [
    'show_restaurant_logo', 'show_restaurant_name', 'show_branch_name', 'show_branch_address',
    'show_vat_number', 'show_cr_number', 'show_order_type', 'show_table_number', 'show_total_guest',
    'show_waiter', 'show_customer_name', 'show_customer_phone', 'show_customer_address', 'show_tax',
    'show_payment_details', 'show_payment_status', 'show_payment_qr_code',
  ];

  static const _onByDefault = {
    'show_restaurant_name', 'show_branch_address', 'show_order_type', 'show_table_number',
    'show_total_guest', 'show_customer_name', 'show_customer_phone', 'show_customer_address',
    'show_tax', 'show_payment_details',
  };

  bool shows(String flag) => asBool(json[flag], fallback: _onByDefault.contains(flag));

  Map<String, dynamic> get _extras => asMap(json['receipt_extras']);
  Map<String, dynamic> get _profile => asMap(json['profile']);

  bool get english => asString(_list(json['receipt_languages']).firstOrNull) == 'en';
  String get footerText => asString(json['footer_text']) ?? '';

  bool get greeting => asBool(_extras['greeting'], fallback: true);
  bool get savings => asBool(_extras['savings'], fallback: true);
  bool get bestSeller => asBool(_extras['best_seller']);
  bool get pickupStub => asBool(_extras['pickup_stub']);
  ReceiptQr get qr => ReceiptQr.values.asNameMap()[asString(_extras['qr'])] ?? ReceiptQr.none;
  String get signature => asString(_extras['signature']) ?? '';
  List<String> get dailyLines => [
        for (final line in _list(_extras['daily_lines']))
          if ((asString(line) ?? '').trim().isNotEmpty) asString(line)!.trim(),
      ];
  ReceiptCoupon? get coupon => ReceiptCoupon.fromJson(_extras['coupon']);
  ReceiptLoyalty? get loyalty => ReceiptLoyalty.fromJson(_extras['loyalty']);

  String get restaurantName => asString(_profile['restaurant_name']) ?? '';
  String? get logoUrl => asString(_profile['logo_url']);
  String? get menuUrl => asString(_profile['menu_url']);
  String? get paymentQrUrl => asString(json['payment_qr_code_url']);
  String get phone => asString(_profile['phone']) ?? '';
  String get branchName => asString(_profile['branch_name']) ?? '';
  String get branchAddress => asString(_profile['branch_address']) ?? '';
  String get vatNumber => asString(_profile['vat_number']) ?? '';
  String get crNumber => asString(_profile['cr_number']) ?? '';
  Set<int> get bestSellerIds => {for (final id in _list(json['best_seller_item_ids'])) ?asInt(id)};

  /// The line printed today, the same on every receipt of the day.
  String? dailyLine(DateTime day) {
    final lines = dailyLines;
    if (lines.isEmpty) return null;
    final dayNumber = DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    return lines[dayNumber % lines.length];
  }

  ReceiptOptions withFlag(String flag, bool on) => ReceiptOptions({...json, flag: on});

  ReceiptOptions withLanguage({required bool english}) => ReceiptOptions({
        ...json,
        'receipt_languages': [english ? 'en' : 'ar'],
      });

  ReceiptOptions withFooter(String text) => ReceiptOptions({...json, 'footer_text': text.trim()});

  ReceiptOptions withExtra(String key, Object? value) => ReceiptOptions({
        ...json,
        'receipt_extras': {..._extras, key: value},
      });

  /// What the till may change: the header and the best sellers stay the server's.
  Map<String, dynamic> toServer() => {
        for (final flag in flags) flag: shows(flag),
        'footer_text': footerText,
        'receipt_languages': [english ? 'en' : 'ar'],
        'receipt_extras': {
          'greeting': greeting,
          'savings': savings,
          'best_seller': bestSeller,
          'pickup_stub': pickupStub,
          'qr': qr.name,
          'signature': signature,
          'daily_lines': dailyLines,
          'coupon': coupon?.toJson(),
          'loyalty': loyalty?.toJson(),
        },
      };
}

// SUMMARY
// What the customer receipt prints, as the dashboard and the till set it: the dashboard's show/hide
// switches, the language, the footer and the extra touches (greeting, savings, QR, signature, daily
// lines, coupon, loyalty card, pickup stub), plus the restaurant header and best sellers the server sends.
