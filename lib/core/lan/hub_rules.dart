const _moneyTransitions = <String, List<String>>{
  'draft': ['kot', 'billed', 'canceled'],
  'kot': ['billed', 'canceled'],
  'billed': ['payment_due', 'partially_paid', 'paid', 'canceled'],
  'payment_due': ['partially_paid', 'paid', 'canceled'],
  'partially_paid': ['paid', 'canceled'],
  'paid': [],
  'canceled': [],
};

const _serviceTransitions = <String, List<String>>{
  'placed': ['confirmed', 'cancelled'],
  'confirmed': ['preparing', 'food_ready', 'ready_for_pickup', 'served', 'cancelled'],
  'preparing': ['food_ready', 'cancelled'],
  'food_ready': ['ready_for_pickup', 'served', 'out_for_delivery', 'cancelled'],
  'ready_for_pickup': ['picked_up', 'cancelled'],
  'picked_up': ['out_for_delivery', 'cancelled'],
  'out_for_delivery': ['reached_destination', 'delivered', 'cancelled'],
  'reached_destination': ['delivered', 'cancelled'],
  'served': ['completed', 'cancelled'],
  'delivered': [],
  'completed': [],
  'cancelled': [],
};

const _serviceByType = <String, Map<String, List<String>>>{
  'dine_in': {
    'placed': ['confirmed', 'cancelled'],
    'confirmed': ['preparing', 'food_ready', 'served', 'cancelled'],
    'preparing': ['food_ready', 'cancelled'],
    'food_ready': ['served', 'cancelled'],
    'served': ['completed', 'cancelled'],
    'completed': [],
    'cancelled': [],
  },
  'pickup': {
    'placed': ['confirmed', 'cancelled'],
    'confirmed': ['preparing', 'food_ready', 'ready_for_pickup', 'cancelled'],
    'preparing': ['food_ready', 'cancelled'],
    'food_ready': ['ready_for_pickup', 'cancelled'],
    'ready_for_pickup': ['picked_up', 'cancelled'],
    'picked_up': ['completed', 'cancelled'],
    'completed': [],
    'cancelled': [],
  },
  'delivery': {
    'placed': ['confirmed', 'cancelled'],
    'confirmed': ['preparing', 'food_ready', 'cancelled'],
    'preparing': ['food_ready', 'cancelled'],
    'food_ready': ['out_for_delivery', 'cancelled'],
    'out_for_delivery': ['reached_destination', 'delivered', 'cancelled'],
    'reached_destination': ['delivered', 'cancelled'],
    'delivered': ['completed'],
    'completed': [],
    'cancelled': [],
  },
};

const _moneyAliases = {'cancelled': 'canceled', 'due': 'payment_due', 'partially-paid': 'partially_paid'};
const _serviceAliases = {'canceled': 'cancelled', 'prepared': 'food_ready', 'ready': 'food_ready'};
const _typeAliases = {'dinein': 'dine_in', 'takeaway': 'pickup', 'take_away': 'pickup', 'pick_up': 'pickup'};

String? normalizeMoney(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  final key = value.trim().toLowerCase();
  return _moneyAliases[key] ?? key;
}

String? normalizeService(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  final key = value.trim().toLowerCase();
  return _serviceAliases[key] ?? key;
}

String? normalizeOrderType(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  final key = value.trim().toLowerCase().replaceAll(RegExp(r'[ -]'), '_');
  return _typeAliases[key] ?? key;
}

List<String> allowedMoney(String? from) => _moneyTransitions[from] ?? const [];

List<String> allowedService(String? from, String? orderType) {
  final graph = _serviceByType[normalizeOrderType(orderType)];
  if (graph == null) return _serviceTransitions[from] ?? const [];
  final allowed = [...?graph[from]];
  if (from != null && !graph.containsKey(from)) allowed.add('completed');
  return allowed.toSet().toList();
}

/// The backend's refusal for a move, or null when the move is allowed.
String? serviceMoveError(String? from, String? to, String? orderType) {
  if (to == null) return 'No service status was given.';
  if (!_serviceTransitions.containsKey(to)) {
    return 'Unknown service status "$to". Allowed values: ${_serviceTransitions.keys.join(', ')}.';
  }
  if (from == null || from == to) return null;
  final allowed = allowedService(from, orderType);
  if (allowed.contains(to)) return null;
  return 'The service status cannot move from "$from" to "$to". '
      '${allowed.isEmpty ? 'The order is finished on this axis.' : 'Allowed after "$from": ${allowed.join(', ')}.'}';
}

String moneyTargetForPayment(int paidMinor, int totalMinor) {
  if (paidMinor <= 0) return 'payment_due';
  return paidMinor >= totalMinor ? 'paid' : 'partially_paid';
}

/// Money and service statuses a new order starts with, by the action it was sent with.
({String money, String service}) statusesForAction(String? action) => switch (action) {
      'bill' || 'billed' => (money: 'billed', service: 'confirmed'),
      'kot' => (money: 'kot', service: 'confirmed'),
      _ => (money: 'draft', service: 'placed'),
    };

/// Same rule as the backend's open-order-on-table check: drafts and cancelled
/// orders never hold a table, and an order finished on the service axis frees it.
bool holdsTable(String? money, String? service) {
  if (money == 'draft' || money == 'canceled') return false;
  if (service == null || service.isEmpty) return money != 'paid';
  return service != 'cancelled' && service != 'completed';
}

// SUMMARY
// The TableTrack backend's order rules, copied for the main till to apply while offline:
// the money and per-order-type service transition graphs with their aliases, the refusal
// text for a bad service move, the money status after a payment, the statuses a new order
// starts with, and whether an order still holds its table.
