import '../../../core/json.dart';
import '../../../core/money.dart';

class Denomination {
  const Denomination({
    this.id = 0,
    required this.value,
    required this.count,
    this.name = '',
    this.isNote = false,
  });

  /// The server's own id. The close call sends counts by this id, never by the
  /// note value, so a denomination the server renames or revalues still lines up.
  final int id;
  final Money value;
  final int count;
  final String name;
  final bool isNote;

  Money get total => value * count;

  factory Denomination.fromJson(Map<String, dynamic> json) => Denomination(
    id: asInt(pick(json, ['id'])) ?? 0,
    value: asMoney(pick(json, ['value', 'denomination', 'amount'])),
    count: asInt(pick(json, ['count', 'quantity'])) ?? 0,
    name: asString(pick(json, ['name'])) ?? '',
    isNote: asString(pick(json, ['type'])) == 'note',
  );
}

typedef CashDrawer = ({int id, String name});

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
    this.runningTotal = Money.zero,
    this.totalSales = Money.zero,
    this.serverExpectedCash,
    this.serverDiscrepancy,
    this.localUuid,
    this.openOrders = const [],
    this.canceledOrders = 0,
    this.safeDrops = Money.zero,
    this.paymentMethods = const [],
    this.cashRegisterId,
  });

  /// A shift opened on this till while offline: no server id yet, only the
  /// uuid its open was queued under.
  CashSession.local({
    required String uuid,
    required this.openingBalance,
    this.openedAt,
  }) : id = 0,
       localUuid = uuid,
       cashSales = Money.zero,
       cardSales = Money.zero,
       walletSales = Money.zero,
       deliveryAppSales = Money.zero,
       creditSales = Money.zero,
       refunds = Money.zero,
       cashIn = Money.zero,
       cashOut = Money.zero,
       ordersCount = 0,
       openedByName = null,
       deviceName = null,
       countedCash = null,
       status = 'open',
       runningTotal = openingBalance,
       totalSales = Money.zero,
       serverExpectedCash = null,
       serverDiscrepancy = null,
       openOrders = const [],
       canceledOrders = 0,
       safeDrops = Money.zero,
       paymentMethods = const [],
       cashRegisterId = null;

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

  /// What should be in the drawer right now, from `totals.running_total`. For an
  /// open shift the stored columns are zero, so this is the only live figure.
  final Money runningTotal;

  /// All sales in the shift, cash and card, from `sales.total_sales`.
  final Money totalSales;

  /// The drawer figures the server itself computed, when the response carries
  /// them. The local arithmetic below is only a fallback: on close the server
  /// owns `expected_cash` and `discrepancy`, and what it sends is what the
  /// cashier must see.
  final Money? serverExpectedCash;
  final Money? serverDiscrepancy;
  final String? localUuid;

  // Orders of this shift still owed money; the server refuses the close until they are settled.
  final List<({int id, String number})> openOrders;
  final int canceledOrders;
  final Money safeDrops;
  final List<({String method, Money amount, int count})> paymentMethods;
  final int? cashRegisterId;

  bool get isOpen => status.toLowerCase() == 'open';

  bool get awaitsApproval => status.toLowerCase() == 'pending_approval';

  /// What should be in the drawer: the server's own figure when it sent one,
  /// otherwise opening + cash sales − cash refunds + in − out.
  Money get expectedCash =>
      serverExpectedCash ??
      (openingBalance + cashSales - refunds + cashIn - cashOut);

  /// Sales that never touch the drawer.
  Money get outOfDrawerSales =>
      cardSales + walletSales + deliveryAppSales + creditSales;

  Money get difference =>
      serverDiscrepancy ?? ((countedCash ?? Money.zero) - expectedCash);

  /// All sales in the shift, cash and card together. Falls back to cash sales
  /// when the route sends no total.
  Money get salesTotal => totalSales.minor == 0 ? cashSales : totalSales;

  /// `GET /pos/cash-register/sessions/{id}/summary` nests its numbers:
  /// `session.*`, `totals.*` and `sales.*`. Flat shapes are still read as a
  /// fallback so the older routes keep working.
  factory CashSession.fromJson(Map<String, dynamic> json) {
    final session = asMap(json['session']);
    final totals = asMap(json['totals']);
    final sales = asMap(json['sales']);
    final openedBy = asMap(session['opened_by']);
    final register = asMap(session['cash_register']);

    Object? first(List<Object?> values) {
      for (final value in values) {
        if (value == null) continue;
        if (value.toString().trim().isEmpty) continue;
        return value;
      }
      return null;
    }

    Money money(List<Object?> values) => asMoney(first(values));
    int number(List<Object?> values) => asInt(first(values)) ?? 0;

    return CashSession(
      cashRegisterId: asInt(first([register['id'], json['cash_register_id'], session['cash_register_id']])),
      canceledOrders: number([sales['canceled_orders'], json['canceled_orders']]),
      safeDrops: money([totals['safe_drops'], json['safe_drops']]),
      paymentMethods: [
        for (final row in asMapList(sales['payment_methods']))
          (method: asString(row['method']) ?? '', amount: asMoney(row['amount']), count: asInt(row['payments']) ?? 0),
      ],
      openOrders: [
        for (final order in asMapList(json['open_orders']))
          if (asInt(order['id']) case final id?) (id: id, number: '${order['number'] ?? id}'),
      ],
      id: number([session['id'], json['id'], json['session_id']]),
      openingBalance: money([
        session['opening_float'],
        json['opening_float'],
        totals['opening_float'],
        json['opening_balance'],
        json['opening_cash'],
        json['cash_in_hand'],
      ]),
      cashSales: money([
        session['cash_sales_total'],
        // `/sessions/active` sends the drawer figures flat, not nested.
        json['cash_sales_total'],
        // The summary renamed this column; the old key stays as a fallback.
        totals['drawer_cash_sales'],
        totals['cash_sales'],
        sales['cash_sales'],
        json['cash_sales'],
      ]),
      cardSales: money([
        sales['card_sales'],
        json['card_sales'],
        json['total_card'],
      ]),
      walletSales: money([json['wallet_sales'], json['online_sales']]),
      deliveryAppSales: money([
        json['delivery_app_sales'],
        json['platform_sales'],
      ]),
      creditSales: money([json['credit_sales'], json['due_sales']]),
      refunds: money([
        totals['refunds'],
        json['refunds'],
        json['total_refunds'],
      ]),
      cashIn: money([
        session['cash_in_total'],
        totals['cash_in'],
        json['cash_in'],
      ]),
      cashOut: money([
        session['cash_out_total'],
        totals['cash_out'],
        json['cash_out'],
      ]),
      ordersCount: number([
        sales['orders_count'],
        session['orders_count'],
        json['orders_count'],
        json['transactions_count'],
      ]),
      openedAt: asDate(
        first([session['opened_at'], json['opened_at'], json['started_at']]),
      ),
      openedByName: asString(
        first([openedBy['name'], json['opened_by_name'], json['user_name']]),
      ),
      deviceName: asString(
        first([register['name'], json['device_name'], json['machine_name']]),
      ),
      countedCash:
          first([json['counted_cash'], session['counted_cash']]) == null
          ? null
          : money([json['counted_cash'], session['counted_cash']]),
      status: (asString(first([session['status'], json['status']])) ?? 'open')
          .toLowerCase(),
      runningTotal: money([
        totals['running_total'],
        session['running_total'],
        json['running_total'],
        json['expected_cash'],
        session['expected_cash'],
      ]),
      totalSales: money([
        sales['total_sales'],
        json['total_sales'],
        json['gross_sales'],
      ]),
      serverExpectedCash:
          first([
                json['expected_cash'],
                session['expected_cash'],
                totals['expected_cash'],
              ]) ==
              null
          ? null
          : money([
              json['expected_cash'],
              session['expected_cash'],
              totals['expected_cash'],
            ]),
      serverDiscrepancy:
          first([
                json['discrepancy'],
                session['discrepancy'],
                totals['discrepancy'],
              ]) ==
              null
          ? null
          : money([
              json['discrepancy'],
              session['discrepancy'],
              totals['discrepancy'],
            ]),
    );
  }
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

  /// The reason as a merchant reads it. The server sends raw English phrases
  /// ("POS cash payment", "capture"), so known ones are translated and anything
  /// else is left out rather than printed raw.
  String get reasonLabel => switch (reason.trim().toLowerCase()) {
    'pos cash payment' => 'بيع كاش',
    'pos card payment' => 'بيع بالبطاقة',
    'capture' => 'رصيد افتتاحي',
    'opening float' => 'رصيد افتتاحي',
    'safe drop' => 'سحب للخزنة',
    'refund' => 'مرتجع',
    '' => '',
    _ => '',
  };

  String get kindLabel => switch (kind.toLowerCase()) {
    'opening_float' => 'رصيد افتتاحي',
    'cash_sale' => 'بيع كاش',
    'card_sale' => 'بيع بالبطاقة',
    'in' || 'cash_in' || 'deposit' => 'إيداع',
    'out' || 'cash_out' || 'safe_drop' || 'drop' => 'مسحوب',
    'refund' => 'مرتجع',
    _ => kind,
  };

  factory CashMovement.fromJson(Map<String, dynamic> json) => CashMovement(
    id: asInt(pick(json, ['id'])) ?? 0,
    kind: asString(pick(json, ['type', 'kind', 'transaction_type'])) ?? 'in',
    amount: asMoney(pick(json, ['amount', 'value'])),
    reason: asString(pick(json, ['reason', 'note', 'description'])) ?? '',
    userName: asString(pick(json, ['user_name', 'by', 'cashier'])) ?? '',
    at: asDate(pick(json, ['happened_at', 'created_at', 'at', 'time'])),
  );
}

class RegisterRules {
  const RegisterRules({this.forceOpen = false, this.canApprove = false});

  factory RegisterRules.fromJson(Map<String, dynamic> json) => RegisterRules(
    forceOpen: asBool(json['force_open']),
    canApprove: asBool(json['can_approve']),
  );

  final bool forceOpen;
  final bool canApprove;
}

// SUMMARY
// Cash drawer data: a drawer, banknote denominations, a shift with its drawer, sales, payment methods, cancellations,
// drawer figures and unpaid orders as the server reports them, a cash movement, and the register rules.
