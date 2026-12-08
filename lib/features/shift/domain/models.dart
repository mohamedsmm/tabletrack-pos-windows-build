import '../../../core/json.dart';
import '../../../core/money.dart';

class Denomination {
  const Denomination({required this.value, required this.count});

  final Money value;
  final int count;

  Money get total => value * count;

  factory Denomination.fromJson(Map<String, dynamic> json) => Denomination(
        value: asMoney(pick(json, ['value', 'denomination', 'amount'])),
        count: asInt(pick(json, ['count', 'quantity'])) ?? 0,
      );
}

class CashSession {
  const CashSession({
    required this.id,
    required this.openingBalance,
    required this.cashSales,
    required this.cardSales,
    required this.walletSales,
    required this.deliveryAppSales,
    required this.creditSales,
    required this.refunds,
    required this.cashIn,
    required this.cashOut,
    required this.ordersCount,
    this.openedAt,
    this.openedByName,
    this.deviceName,
    this.countedCash,
    this.status = 'open',
  });

  final int id;
  final Money openingBalance;
  final Money cashSales;
  final Money cardSales;
  final Money walletSales;
  final Money deliveryAppSales;
  final Money creditSales;
  final Money refunds;
  final Money cashIn;
  final Money cashOut;
  final int ordersCount;
  final DateTime? openedAt;
  final String? openedByName;
  final String? deviceName;
  final Money? countedCash;
  final String status;

  bool get isOpen => status.toLowerCase() == 'open';

  /// What should be in the drawer: opening + cash sales − cash refunds + in − out.
  Money get expectedCash =>
      openingBalance + cashSales - refunds + cashIn - cashOut;

  /// Sales that never touch the drawer.
  Money get outOfDrawerSales => cardSales + walletSales + deliveryAppSales + creditSales;

  Money get difference => (countedCash ?? Money.zero) - expectedCash;

  factory CashSession.fromJson(Map<String, dynamic> json) => CashSession(
        id: asInt(pick(json, ['id', 'session_id'])) ?? 0,
        openingBalance: asMoney(pick(json, ['opening_balance', 'opening_cash', 'cash_in_hand'])),
        cashSales: asMoney(pick(json, ['cash_sales', 'total_cash', 'cash'])),
        cardSales: asMoney(pick(json, ['card_sales', 'total_card'])),
        walletSales: asMoney(pick(json, ['wallet_sales', 'online_sales'])),
        deliveryAppSales: asMoney(pick(json, ['delivery_app_sales', 'platform_sales'])),
        creditSales: asMoney(pick(json, ['credit_sales', 'due_sales'])),
        refunds: asMoney(pick(json, ['refunds', 'total_refunds', 'cash_refunds'])),
        cashIn: asMoney(pick(json, ['cash_in', 'total_cash_in', 'deposits'])),
        cashOut: asMoney(pick(json, ['cash_out', 'total_cash_out', 'withdrawals'])),
        ordersCount: asInt(pick(json, ['orders_count', 'total_orders'])) ?? 0,
        openedAt: asDate(pick(json, ['opened_at', 'started_at', 'created_at'])),
        openedByName: asString(pick(json, ['opened_by_name', 'user_name', 'cashier'])),
        deviceName: asString(pick(json, ['device_name', 'machine_name'])),
        countedCash: pick(json, ['counted_cash', 'closing_balance']) == null
            ? null
            : asMoney(pick(json, ['counted_cash', 'closing_balance'])),
        status: (asString(pick(json, ['status'])) ?? 'open').toLowerCase(),
      );
}

class CashMovement {
  const CashMovement({
    required this.id,
    required this.kind,
    required this.amount,
    required this.reason,
    required this.userName,
    required this.at,
  });

  final int id;
  final String kind;
  final Money amount;
  final String reason;
  final String userName;
  final DateTime? at;

  String get kindLabel => switch (kind.toLowerCase()) {
        'in' || 'cash_in' || 'deposit' => 'إيداع',
        'out' || 'cash_out' => 'مصروف',
        'safe_drop' || 'drop' => 'سحب',
        'refund' => 'مرتجع',
        _ => kind,
      };

  factory CashMovement.fromJson(Map<String, dynamic> json) => CashMovement(
        id: asInt(pick(json, ['id'])) ?? 0,
        kind: asString(pick(json, ['type', 'kind', 'transaction_type'])) ?? 'in',
        amount: asMoney(pick(json, ['amount', 'value'])),
        reason: asString(pick(json, ['reason', 'note', 'description'])) ?? '',
        userName: asString(pick(json, ['user_name', 'by', 'cashier'])) ?? '',
        at: asDate(pick(json, ['created_at', 'at', 'time'])),
      );
}
