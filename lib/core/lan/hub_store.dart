import '../../features/catalog/domain/models.dart';
import '../../features/taxes/domain/models.dart';
import '../../features/taxes/domain/order_pricing.dart';
import '../api/api_client.dart';
import '../db/kv_cache.dart';
import '../json.dart';
import '../money.dart';
import 'hub_rules.dart';

class HubReply {
  const HubReply(this.status, this.body);

  final int status;
  final Map<String, dynamic> body;

  static HubReply ok(Object? data, [String message = 'OK']) =>
      HubReply(200, {'success': true, 'message': message, 'data': data});

  static HubReply refuse(String message, [int status = 422]) =>
      HubReply(status, {'success': false, 'message': message});
}

/// The main till's own copy of the orders and tables while TableTrack cannot be
/// reached. It answers the order routes with the backend's rules and keeps every
/// write in order, so it can be sent upstream once the internet is back.
class HubStore {
  HubStore(this._cache);

  final KvCache _cache;

  static const _stateKey = 'hub.state';
  static const _getPrefix = 'hub.get.';

  // Orders written here while offline, by id: local orders have negative ids.
  Map<String, dynamic> _orders = {};
  // The last server version of every order seen through the hub.
  Map<String, dynamic> _known = {};
  List<int> _freed = [];
  List<Map<String, dynamic>> outbox = [];
  int _seq = 0;
  bool _autoComplete = true;

  // Local order and line ids mapped to the ids the server gave them on upload.
  Map<String, dynamic> serverIds = {};
  Map<String, dynamic> serverItemIds = {};
  Map<String, dynamic> serverKotIds = {};

  // Kitchen ticket statuses changed here while offline, by ticket id.
  Map<String, dynamic> _kotStatus = {};

  // Writes the server refused on upload, kept so the manager can see them.
  List<Map<String, dynamic>> failed = [];

  bool get hasPending => outbox.isNotEmpty;

  Future<void> load() async {
    final state = asMap(await _cache.read(_stateKey));
    _orders = asMap(state['orders']);
    _known = asMap(state['known']);
    _freed = [for (final id in (state['freed'] as List? ?? const [])) ?asInt(id)];
    outbox = asMapList(state['outbox']);
    _seq = asInt(state['seq']) ?? 0;
    _autoComplete = state['auto_complete'] != false;
    serverIds = asMap(state['server_ids']);
    serverItemIds = asMap(state['server_item_ids']);
    serverKotIds = asMap(state['server_kot_ids']);
    _kotStatus = asMap(state['kot_status']);
    failed = asMapList(state['failed']);
  }

  Future<void> save() => _cache.write(_stateKey, {
        'orders': _orders,
        'known': _known,
        'freed': _freed,
        'outbox': outbox,
        'seq': _seq,
        'auto_complete': _autoComplete,
        'server_ids': serverIds,
        'server_item_ids': serverItemIds,
        'server_kot_ids': serverKotIds,
        'kot_status': _kotStatus,
        'failed': failed,
      });

  /// Everything upstream answered is cleared once the queue is empty: the server is the truth again.
  Future<void> settle() async {
    if (outbox.isNotEmpty) return;
    _orders = {};
    _freed = [];
    _kotStatus = {};
    await save();
  }

  static String cacheKey(String path, Map<String, String> query) {
    final keys = query.keys.where((key) => key != 'pos_machine_token').toList()..sort();
    return '$_getPrefix$path?${keys.map((key) => '$key=${query[key]}').join('&')}';
  }

  Future<dynamic> cachedGet(String path, Map<String, String> query) =>
      _cache.read(cacheKey(path, query));

  /// Called with every successful upstream answer, so the till can carry on from it offline.
  Future<void> remember(String method, String path, Map<String, String> query, dynamic body) async {
    if (method == 'GET') await _cache.write(cacheKey(path, query), body);
    final data = body is Map ? body['data'] : null;
    if (method == 'GET' && path == '/pos/orders' && data is List) {
      // The open-orders list is the whole set of open orders, so it replaces what was known.
      if (query['billing_status'] == 'open') _known = {};
      for (final row in asMapList(data)) {
        _know(row);
      }
    } else if (method == 'GET' && _orderPath.hasMatch(path) && data is Map) {
      _know(asMap(data));
    } else if (method != 'GET' && _orderAction.hasMatch(path)) {
      // Seen again on the next open-orders refresh if it is still open.
      _known.remove(_orderAction.firstMatch(path)!.group(1));
    }
    if (method == 'POST' && path.endsWith('/pay') && data is Map) {
      // The restaurant setting is learnt from what the server did on the last full payment.
      if (normalizeMoney(asString(data['money_status'])) == 'paid') {
        _autoComplete = normalizeService(asString(data['service_status'])) == 'completed';
      }
    }
    await save();
  }

  void _know(Map<String, dynamic> order) {
    final open = holdsTable(_money(order), _service(order));
    if (open) {
      _known['${order['id']}'] = order;
    } else {
      _known.remove('${order['id']}');
    }
  }

  static final _orderPath = RegExp(r'^/pos/orders/(-?\d+)$');
  static final _orderAction = RegExp(r'^/pos/orders/(-?\d+)/(items|kot|status|cancel|pay)$');
  static final _kotStatusPath = RegExp(r'^/pos/kots/(-?\d+)/status$');
  static const _kotStatuses = ['pending_confirmation', 'in_kitchen', 'food_ready', 'served', 'cancelled'];

  /// The local answer for an order or table route, or null when the route is not handled offline.
  Future<HubReply?> handle(
    String method,
    String path,
    Map<String, String> query,
    Map<String, dynamic> body,
    String? auth,
  ) async {
    if (method == 'GET' && path == '/pos/tables') return _tables(query);
    if (method == 'GET' && path == '/pos/orders') return _list(query);
    if (method == 'GET' && path == '/pos/kots') return _kotList(query);
    final single = _orderPath.firstMatch(path);
    if (single != null && method == 'GET') {
      final order = await _order(single.group(1)!);
      return order == null ? null : HubReply.ok(_describe(order));
    }
    HubReply? reply;
    final kotStatus = _kotStatusPath.firstMatch(path);
    if (method == 'POST' && path == '/pos/orders') {
      reply = await _create(body);
    } else if (kotStatus != null && method == 'PUT') {
      reply = await _setKotStatus(kotStatus.group(1)!, body);
    } else if (single != null && method == 'PUT') {
      reply = await _withOrder(single.group(1)!, (order) => _update(order, body));
    } else {
      final action = _orderAction.firstMatch(path);
      if (action == null) return null;
      final id = action.group(1)!;
      reply = await switch ((method, action.group(2))) {
        ('PUT', 'items') => _withOrder(id, (order) => _addItems(order, body)),
        ('POST', 'kot') => _withOrder(id, (order) => _kot(order, body)),
        ('POST', 'status') => _withOrder(id, (order) => _status(order, body)),
        ('POST', 'cancel') => _withOrder(id, (order) => _cancel(order, body)),
        ('POST', 'pay') => _withOrder(id, (order) => _pay(order, body)),
        _ => Future.value(null),
      };
    }
    if (reply == null) return null;
    if (reply.status == 200 && reply.body['duplicate'] != true) {
      outbox.add({
        'method': method,
        'path': path,
        'query': query,
        'body': body,
        'auth': auth,
        if (reply.body['local_items'] != null) 'local_items': reply.body.remove('local_items'),
        if (method == 'POST' && path == '/pos/orders') 'local_id': asMap(reply.body['data'])['id'],
        if (method == 'POST' && path.endsWith('/kot')) 'local_kot': asMap(reply.body['data'])['kot_id'],
      });
    }
    await save();
    return reply;
  }

  // A server order is its last full answer with the fresher open-list row on top.
  Future<Map<String, dynamic>?> _order(String id) async {
    final local = _orders[id];
    if (local != null) return Map<String, dynamic>.from(asMap(local));
    final cached = asMap(await cachedGet('/pos/orders/$id', const {}));
    final detail = asMap(cached['data']);
    final known = asMap(_known[id]);
    if (detail.isEmpty && known.isEmpty) return null;
    final order = {...detail, ...known, if (detail['items'] != null) 'items': detail['items']};
    // Flattened, so the figures changed here are the ones the tills read.
    final financials = asMap(order.remove('financials'));
    order.remove('cart');
    for (final key in const ['total', 'amount_paid', 'sub_total', 'tax_total', 'charges_total', 'discount_amount']) {
      order[key] ??= financials[key];
    }
    return order;
  }

  Future<HubReply?> _withOrder(
    String id,
    Future<HubReply?> Function(Map<String, dynamic> order) action,
  ) async {
    final order = await _order(id);
    if (order == null) return null;
    return action(order);
  }

  void _put(Map<String, dynamic> order) => _orders['${order['id']}'] = order;

  String? _money(Map<String, dynamic> order) =>
      normalizeMoney(asString(order['money_status'] ?? order['status']));

  String? _service(Map<String, dynamic> order) =>
      normalizeService(asString(order['service_status'] ?? order['order_status']));

  String? _type(Map<String, dynamic> order) => normalizeOrderType(
      asString(order['order_type_slug'] ?? order['order_type'] ?? order['type']));

  void _setStatuses(Map<String, dynamic> order, {String? money, String? service}) {
    if (money != null) order['status'] = order['money_status'] = money;
    if (service != null) order['order_status'] = order['service_status'] = service;
  }

  Map<String, dynamic> _describe(Map<String, dynamic> order) {
    final money = _money(order);
    final service = _service(order);
    return {
      ...order,
      'money_status': money,
      'service_status': service,
      'money_allowed_next': allowedMoney(money),
      'service_allowed_next': allowedService(service, _type(order)),
    };
  }

  Iterable<Map<String, dynamic>> get _allOrders sync* {
    for (final entry in _known.entries) {
      if (!_orders.containsKey(entry.key)) yield asMap(entry.value);
    }
    for (final order in _orders.values) {
      yield asMap(order);
    }
  }

  Map<String, dynamic>? _holderOf(int tableId, {Object? except}) {
    for (final order in _allOrders) {
      if (asInt(order['table_id']) != tableId || '${order['id']}' == '$except') continue;
      if (holdsTable(_money(order), _service(order))) return order;
    }
    return null;
  }

  void _occupy(int? tableId) {
    if (tableId != null) _freed.remove(tableId);
  }

  // Same as the backend: a table is released only when nothing else is open on it.
  bool _release(Map<String, dynamic> order) {
    final tableId = asInt(order['table_id']);
    if (tableId == null || _holderOf(tableId, except: order['id']) != null) return false;
    if (!_freed.contains(tableId)) _freed.add(tableId);
    return true;
  }

  Future<List<Map<String, dynamic>>> _tableRows([Map<String, String> query = const {'include_running': '1'}]) async {
    final cached = await cachedGet('/pos/tables', query);
    final map = asMap(cached);
    final rows = map['tables'] ?? asMap(map['data'])['tables'] ?? map['data'] ?? cached;
    return asMapList(rows);
  }

  Future<HubReply?> _tables(Map<String, String> query) async {
    final rows = [
      for (final table in await _tableRows(query)) _tableState(Map<String, dynamic>.from(table)),
    ];
    if (rows.isEmpty) return null;
    return HubReply.ok(rows);
  }

  Map<String, dynamic> _tableState(Map<String, dynamic> table) {
    final id = asInt(table['id'] ?? table['table_id']) ?? 0;
    final holder = _holderOf(id);
    if (holder != null) {
      return {
        ...table,
        'is_running': true,
        'available_status': 'running',
        'order_number': holder['order_number'],
        'running_total': holder['total'],
      };
    }
    if (_freed.contains(id)) {
      return {...table, 'is_running': false, 'available_status': 'available', 'order_number': null};
    }
    return table;
  }

  Future<HubReply> _list(Map<String, String> query) async {
    final cached = asMap(await cachedGet('/pos/orders', query));
    final rows = <String, Map<String, dynamic>>{
      for (final row in asMapList(cached['data'])) '${row['id']}': row,
    };
    for (final entry in _orders.entries) {
      final order = asMap(entry.value);
      if (_matches(order, query)) {
        rows[entry.key] = _describe(order);
      } else {
        rows.remove(entry.key);
      }
    }
    final data = rows.values.toList()
      ..sort((a, b) => (asInt(b['id']) ?? 0).abs().compareTo((asInt(a['id']) ?? 0).abs()));
    final local = data.where((row) => (asInt(row['id']) ?? 0) < 0).toList();
    final ordered = [...local, ...data.where((row) => (asInt(row['id']) ?? 0) >= 0)];
    return HubReply(200, {...cached, 'success': true, 'data': ordered, 'total': ordered.length});
  }

  bool _matches(Map<String, dynamic> order, Map<String, String> query) {
    final search = query['search'];
    if (search != null && search.isNotEmpty && !'${order['order_number']}'.contains(search)) return false;
    final billing = query['billing_status'];
    if (billing == 'open' && const ['paid', 'canceled'].contains(_money(order))) return false;
    final status = query['status'];
    if (status != null && status.isNotEmpty && !status.split(',').contains(_service(order))) return false;
    return true;
  }

  Future<List<MenuItem>> _menu() async {
    final cached = await cachedGet('/pos/items', const {});
    if (cached == null) return const [];
    return asMapList(ApiClient.unwrap(cached)).map(MenuItem.fromJson).toList();
  }

  Future<TaxSettings> _pricing() async {
    final map = asMap(await cachedGet('/pos/tax-settings', const {}));
    return TaxSettings.fromJson(map['data'] is Map ? asMap(map['data']) : map);
  }

  // Lines are priced from the menu the till last downloaded, the same way the server prices them.
  Future<List<Map<String, dynamic>>> _price(List<Map<String, dynamic>> items, int? orderTypeId) async {
    final menu = {for (final item in await _menu()) item.id: item};
    final lines = <Map<String, dynamic>>[];
    for (final raw in items) {
      final item = menu[asInt(raw['menu_item_id'] ?? raw['id'])];
      if (item == null) continue;
      final quantity = (asInt(raw['quantity']) ?? 1).clamp(1, 9999);
      final variationId = asInt(raw['variation_id'] ?? raw['menu_item_variation_id']);
      Variation? variation;
      for (final candidate in item.variations) {
        if (candidate.id == variationId) variation = candidate;
      }
      final modifierIds = [for (final mod in (raw['modifiers'] as List? ?? const [])) asInt(mod is Map ? mod['id'] : mod)];
      final modifiers = [
        for (final group in item.modifierGroups)
          for (final option in group.options)
            if (modifierIds.contains(option.id)) option,
      ];
      final unit = (variation?.price ?? item.priceFor(orderTypeId)) +
          modifiers.fold(Money.zero, (sum, option) => sum + option.price);
      lines.add({
        'id': -(++_seq),
        'menu_item_id': item.id,
        'item_name': item.name,
        'quantity': quantity,
        'price': unit.toApi(),
        'amount': (unit * quantity).toApi(),
        'tax_percent': item.taxPercent,
        'variation_name': variation?.name,
        'modifiers': [for (final option in modifiers) {'id': option.id, 'name': option.name}],
        'note': raw['note'],
      });
    }
    return lines;
  }

  List<PricedLine> _pricedLines(List<Map<String, dynamic>> items) => [
        for (final line in items)
          (amount: asMoney(line['amount']), quantity: asInt(line['quantity']) ?? 1, taxPercent: asInt(line['tax_percent']) ?? 0),
      ];

  Future<void> _total(Map<String, dynamic> order) async {
    final subtotal = asMapList(order['items']).fold(Money.zero, (sum, line) => sum + asMoney(line['amount']));
    final price = priceOrder(
      await _pricing(),
      subtotal: subtotal,
      discount: asMoney(order['discount_amount']),
      orderType: asString(order['order_type_slug']) ?? '',
      deliveryFee: asMoney(order['delivery_fee']),
      lines: _pricedLines(asMapList(order['items'])),
    );
    order['sub_total'] = subtotal.toApi();
    order['charges_total'] = price.charges.toApi();
    order['tax_total'] = price.tax.toApi();
    order['total'] = price.total.toApi();
    order['items_count'] = asMapList(order['items']).length;
  }

  // Null without a downloaded menu: the till then keeps the order in its own queue.
  Future<HubReply?> _create(Map<String, dynamic> body) async {
    if ((await _menu()).isEmpty) return null;
    final uuid = asString(body['uuid']);
    for (final order in _orders.values) {
      if (uuid != null && asMap(order)['uuid'] == uuid) {
        return HubReply(200, {'success': true, 'duplicate': true, 'data': _describe(asMap(order))});
      }
    }
    final type = normalizeOrderType(asString(body['order_type']));
    if (type == null) return HubReply.refuse('The order type is required.');
    final tableId = asInt(body['table_id']);
    if (type == 'dine_in' && tableId == null) return HubReply.refuse('A dine-in order needs a table.');
    if (type == 'dine_in') {
      final open = _holderOf(tableId!);
      if (open != null) {
        return HubReply.refuse(
            'Table $tableId already has open order #${open['order_number']}. Add items to that order instead.');
      }
    }
    if (type == 'delivery' && body['customer'] == null && body['customer_id'] == null) {
      return HubReply.refuse('A delivery order needs a customer.');
    }
    final orderTypeId = asInt(body['order_type_id']);
    final items = await _price(asMapList(body['items']), orderTypeId);
    if (items.isEmpty) return HubReply.refuse('The order needs at least one item.');
    String? tableName;
    for (final table in await _tableRows()) {
      if (asInt(table['id'] ?? table['table_id']) == tableId) tableName = asString(table['table_code']);
    }
    final actions = body['actions'];
    final statuses = statusesForAction(actions is List && actions.isNotEmpty ? '${actions.first}' : null);
    final id = -(++_seq);
    final order = <String, dynamic>{
      'id': id,
      'uuid': uuid,
      'order_number': asString(body['device_number']) ?? 'L$_seq',
      'order_type': type,
      'order_type_slug': type,
      'order_type_id': orderTypeId,
      'table_id': tableId,
      'table_name': tableName,
      'pax': body['pax'],
      'customer_name': asMap(body['customer'])['name'],
      'customer_phone': asMap(body['customer'])['phone'],
      'discount_amount': body['discount_amount'],
      'delivery_fee': body['delivery_fee'],
      'items': items,
      'payments': [],
      'kot_ids': [],
      'amount_paid': '0.00',
      'created_at': DateTime.now().toIso8601String(),
      'local': true,
    };
    _setStatuses(order, money: statuses.money, service: statuses.service);
    await _total(order);
    if (holdsTable(statuses.money, statuses.service)) _occupy(tableId);
    _put(order);
    return HubReply(200, {
      'success': true,
      'message': 'Order created',
      'data': _describe(order),
      'local_items': [for (final line in items) line['id']],
    });
  }

  bool _closed(Map<String, dynamic> order) => const ['paid', 'canceled'].contains(_money(order));

  // Changing or removing existing lines is left to the server.
  Future<HubReply?> _addItems(Map<String, dynamic> order, Map<String, dynamic> body) async {
    if (_closed(order)) return HubReply.refuse('Cannot modify a paid or cancelled order');
    final adds = [
      for (final item in asMapList(body['items']))
        if ((item['action'] ?? 'add') == 'add') item,
    ];
    if (adds.length != asMapList(body['items']).length || (await _menu()).isEmpty) return null;
    final lines = await _price(adds, asInt(order['order_type_id']));
    order['items'] = [...asMapList(order['items']), ...lines];
    if ((asInt(order['id']) ?? 0) < 0) {
      await _total(order);
    } else {
      // A server order may be known without all its lines, so its total only grows by the new ones.
      // Priced alone, minus an empty order, so the fixed charges it already carries are not added again.
      final pricing = await _pricing();
      final added = lines.fold(Money.zero, (sum, line) => sum + asMoney(line['amount']));
      final type = asString(order['order_type_slug']) ?? '';
      final grown = priceOrder(pricing, subtotal: added, discount: Money.zero, orderType: type, lines: _pricedLines(lines)).total -
          priceOrder(pricing, subtotal: Money.zero, discount: Money.zero, orderType: type).total;
      order['total'] = (asMoney(order['total']) + grown).toApi();
      order['items_count'] = asMapList(order['items']).length;
    }
    _put(order);
    final added = [for (final line in lines) line['id']];
    return HubReply(200, {
      'success': true,
      'message': 'Order items updated',
      'data': {
        'order_id': order['id'],
        'added_items': added,
        'sub_total': order['sub_total'],
        'total': order['total'],
        'items_count': order['items_count'],
      },
      'local_items': added,
    });
  }

  Future<HubReply> _kot(Map<String, dynamic> order, Map<String, dynamic> body) async {
    final uuid = asString(body['uuid']);
    final kots = asMapList(order['local_kots']);
    for (final kot in kots) {
      if (uuid != null && kot['uuid'] == uuid) {
        return HubReply(200, {'success': true, 'duplicate': true, 'message': 'KOT already created', 'data': kot});
      }
    }
    if (_money(order) == 'canceled' || _service(order) == 'cancelled') {
      return HubReply.refuse('Cannot create KOT for a cancelled order', 400);
    }
    final requested = [for (final id in (body['order_item_ids'] as List? ?? const [])) asInt(id)];
    final lines = [
      for (final line in asMapList(order['items']))
        if (requested.isEmpty || requested.contains(asInt(line['id']))) line,
    ];
    if (lines.isEmpty) return HubReply.refuse('No items to create KOT', 400);
    final id = -(++_seq);
    // Shaped like a row of GET /pos/kots, so the kitchen screens on the network show it as it is.
    final kot = {
      'kot_id': id,
      'id': id,
      'uuid': uuid,
      'kot_number': 'L${-id}',
      'order_id': order['id'],
      'order_number': order['order_number'],
      'order_type': order['order_type_slug'] ?? order['order_type'],
      'table_name': order['table_name'],
      'status': 'pending_confirmation',
      'note': body['note'],
      'items': [
        for (final line in lines)
          {
            'id': line['id'],
            'name': line['item_name'] ?? line['name'],
            'variation': line['variation_name'],
            'quantity': line['quantity'],
            'status': 'pending',
            'note': line['note'],
            'modifiers': line['modifiers'] ?? const [],
          },
      ],
      'items_count': lines.length,
      'created_at': DateTime.now().toIso8601String(),
    };
    order['local_kots'] = [...kots, kot];
    order['kot_ids'] = [...(order['kot_ids'] as List? ?? const []), kot['kot_id']];
    if (const ['draft', 'placed'].contains(_money(order))) {
      _setStatuses(order, money: 'kot', service: 'confirmed');
      _occupy(asInt(order['table_id']));
    }
    _put(order);
    return HubReply(200, {'success': true, 'message': 'KOT created successfully', 'data': kot});
  }

  Iterable<Map<String, dynamic>> get _localKots sync* {
    for (final order in _orders.values) {
      yield* asMapList(asMap(order)['local_kots']);
    }
  }

  Map<String, dynamic> _withKotStatus(Map<String, dynamic> kot) {
    final status = asString(_kotStatus['${kot['id'] ?? kot['kot_id']}']);
    if (status == null) return kot;
    return {
      ...kot,
      'status': status,
      if (status == 'cancelled')
        'items': [for (final item in asMapList(kot['items'])) {...item, 'status': 'cancelled'}],
    };
  }

  // The last server list, with the tickets sent to the kitchen here and the statuses changed here on top.
  Future<HubReply> _kotList(Map<String, String> query) async {
    final cached = asMap(await cachedGet('/pos/kots', query));
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final date = query['date'] ?? today;
    final status = query['status'];
    final rows = [
      for (final kot in [
        for (final local in _localKots)
          if (asString(local['created_at'])?.startsWith(date) ?? false) local,
        ...asMapList(cached['data']),
      ])
        _withKotStatus(kot),
    ].where((kot) => status == null || status.isEmpty || kot['status'] == status).toList();
    return HubReply(200, {
      'success': true,
      'data': rows,
      'meta': {'total': rows.length, 'offset': 0, 'limit': rows.length},
    });
  }

  Future<HubReply> _setKotStatus(String id, Map<String, dynamic> body) async {
    final status = asString(body['status']);
    if (!_kotStatuses.contains(status)) {
      return HubReply.refuse('Invalid status. Valid statuses: ${_kotStatuses.join(', ')}', 400);
    }
    // A server ticket is checked again by the server on upload; a local one must be from here.
    if ((asInt(id) ?? 0) < 0 && !_localKots.any((kot) => '${kot['kot_id']}' == id)) {
      return HubReply.refuse('KOT not found', 404);
    }
    _kotStatus[id] = status;
    return HubReply.ok({'id': asInt(id), 'status': status}, 'KOT status updated');
  }

  Future<HubReply> _status(Map<String, dynamic> order, Map<String, dynamic> body) async {
    final serviceIn = normalizeService(asString(body['service_status'] ?? (body['money_status'] == null ? body['status'] : null)));
    final moneyIn = normalizeMoney(asString(body['money_status']));
    if (serviceIn == 'cancelled' || moneyIn == 'canceled') {
      return HubReply.refuse('Cancelling an order goes through POST /pos/orders/${order['id']}/cancel.');
    }
    if (serviceIn == null && moneyIn == null) return HubReply.refuse('Send money_status, service_status, or both.');
    if (serviceIn != null) {
      final error = serviceMoveError(_service(order), serviceIn, _type(order));
      if (error != null) return HubReply.refuse(error);
    }
    // Same rule as the backend, so an offline finish is not refused once it syncs.
    final owed = asMoney(order['total']).minor - asMoney(order['amount_paid']).minor;
    final finishing = serviceIn == 'delivered' || serviceIn == 'completed';
    if (finishing && owed > 0 && !const ['paid', 'payment_due'].contains(_money(order))) {
      return HubReply.refuse('Collect the order payment before marking it $serviceIn.');
    }
    if (moneyIn != null) {
      final from = _money(order);
      if (from != moneyIn && !allowedMoney(from).contains(moneyIn)) {
        return HubReply.refuse('The money status cannot move from "$from" to "$moneyIn".');
      }
      if (moneyIn == 'paid' || moneyIn == 'partially_paid') {
        final paid = asMoney(order['amount_paid']).minor;
        final total = asMoney(order['total']).minor;
        final matches = moneyIn == 'paid' ? paid >= total : paid > 0 && paid < total;
        if (!matches) {
          return HubReply.refuse(
              'A paid or partially paid order needs matching payments. Use POST /pos/orders/${order['id']}/pay.');
        }
      }
    }
    _setStatuses(order, money: moneyIn, service: serviceIn);
    final tableFreed = serviceIn == 'completed' && _release(order);
    _put(order);
    return HubReply.ok({..._describe(order), 'table_freed': tableFreed});
  }

  Future<HubReply> _cancel(Map<String, dynamic> order, Map<String, dynamic> body) async {
    final money = _money(order);
    final service = _service(order);
    if (money != 'canceled' && !allowedMoney(money).contains('canceled')) {
      return HubReply.refuse('The order could not be canceled: The money status cannot move from "$money" to "canceled".');
    }
    final serviceError = serviceMoveError(service, 'cancelled', _type(order));
    if (serviceError != null) return HubReply.refuse('The order could not be canceled: $serviceError');
    _setStatuses(order, money: 'canceled', service: 'cancelled');
    order['cancel_reason'] = body['cancel_reason_text'];
    final tableFreed = _release(order);
    _put(order);
    return HubReply.ok({..._describe(order), 'table_freed': tableFreed}, 'Order canceled');
  }

  Future<HubReply> _pay(Map<String, dynamic> order, Map<String, dynamic> body) async {
    final uuid = asString(body['uuid']);
    final payments = asMapList(order['payments']);
    for (final payment in payments) {
      if (uuid != null && payment['uuid'] == uuid) {
        return HubReply(200, {'success': true, 'duplicate': true, 'data': payment['reply']});
      }
    }
    if (_closed(order)) return HubReply.refuse('This order is already ${_money(order)}.');
    final total = asMoney(order['total']);
    final paidBefore = asMoney(order['amount_paid']);
    final due = total - paidBefore;
    final amount = asMoney(body['amount']);
    if (amount.minor <= 0) return HubReply.refuse('The amount must be greater than zero.');
    final applied = amount > due ? due : amount;
    final paid = paidBefore + applied;
    final money = moneyTargetForPayment(paid.minor, total.minor);
    _setStatuses(order, money: money);
    if (money == 'paid' && _autoComplete) _setStatuses(order, service: 'completed');
    final service = _service(order);
    final tableFreed = (service == 'completed' || service == 'cancelled') && _release(order);
    order['amount_paid'] = paid.toApi();
    final reply = {
      ..._describe(order),
      'amount_paid': applied.toApi(),
      'change_due': (amount - applied).toApi(),
      'table_freed': tableFreed,
    };
    order['payments'] = [
      ...payments,
      {
        'id': -(++_seq),
        'uuid': uuid,
        'amount': applied.toApi(),
        'payment_method': body['method'] ?? body['payment_method'],
        'created_at': DateTime.now().toIso8601String(),
        'reply': reply,
      },
    ];
    _put(order);
    return HubReply.ok(reply, 'Payment recorded');
  }

  Future<HubReply> _update(Map<String, dynamic> order, Map<String, dynamic> body) async {
    for (final field in const ['service_status', 'money_status', 'status', 'order_status']) {
      if (body[field] != null && '${body[field]}'.isNotEmpty) {
        return HubReply.refuse('Order status is not changed here. Use POST /pos/orders/${order['id']}/status.');
      }
    }
    final actions = body['actions'];
    final action = actions is List && actions.isNotEmpty ? '${actions.first}' : null;
    if (action != null && action.contains('cancel')) {
      return HubReply.refuse('Cancelling an order goes through POST /pos/orders/${order['id']}/cancel.');
    }
    if (action == 'bill' || action == 'billed' || action == 'kot' || action == 'draft') {
      final statuses = statusesForAction(action);
      _setStatuses(order, money: statuses.money, service: statuses.service);
    }
    if (body.containsKey('table_id')) {
      if (_type(order) != 'dine_in') return HubReply.refuse('Table assignment is only allowed for dine-in orders.');
      final to = asInt(body['table_id']);
      final from = asInt(order['table_id']);
      if (to != null && to != from) {
        final open = _holderOf(to, except: order['id']);
        if (open != null) {
          return HubReply.refuse(
              'Table $to already has open order #${open['order_number']}. Merge the orders instead.');
        }
      }
      // The backend frees the old table on a move without looking for other orders.
      if (from != null && from != to && !_freed.contains(from)) _freed.add(from);
      order['table_id'] = to;
      _occupy(to);
      for (final table in await _tableRows()) {
        if (asInt(table['id'] ?? table['table_id']) == to) order['table_name'] = table['table_code'];
      }
    }
    _put(order);
    return HubReply.ok(_describe(order), 'Order updated');
  }
}

// SUMMARY
// The main till's offline order book: keeps the last server answers, answers the table,
// order list, order, create, add-items, KOT, kitchen ticket list and ticket status, status,
// cancel, pay and update routes with the backend's rules (table holding, cancel and payment targets, per-type status graphs, line
// pricing from the cached menu and tax settings), and queues each accepted write for upload.
