import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../diag/trace.dart';
import '../json.dart';
import 'hub_store.dart';
import 'lan_models.dart';

/// Every till's requests pass through here. Online they go to TableTrack as
/// they are; offline the order routes are answered by [HubStore] and the rest
/// are reported as offline, so each till falls back to its own queue.
class HubGateway {
  HubGateway(this._store, this._upstream);

  final HubStore _store;
  final String Function() _upstream;
  final _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 40),
    validateStatus: (_) => true,
    responseType: ResponseType.bytes,
    // Following a redirect turns a POST into a GET, which the server then refuses with 405.
    followRedirects: false,
  ));
  bool _flushing = false;

  // Bumped on every write any till makes, so each till knows at once that tables or orders moved.
  int revision = 0;

  static const _passHeaders = ['authorization', 'content-type', 'accept', 'accept-language'];
  static final _localOrder = RegExp(r'/pos/orders/(-\d+)');
  static final _localKot = RegExp(r'/pos/kots/(-\d+)');

  Future<void> handle(HttpRequest request, String path) async {
    final builder = await request.fold<BytesBuilder>(BytesBuilder(), (b, chunk) => b..add(chunk));
    final bytes = builder.takeBytes();
    final query = request.uri.queryParameters;
    final headers = <String, String>{
      for (final name in _passHeaders)
        if (request.headers.value(name) != null) name: request.headers.value(name)!,
    };
    final orderRoute = path.startsWith('/pos/orders') || path.startsWith('/pos/tables') || path.startsWith('/pos/kots');
    // While writes wait for upload, the order book here is ahead of the server.
    if (!(orderRoute && _store.hasPending)) {
      final reply = await _send(request.method, _mapPath(path), query, bytes, headers);
      if (reply != null) {
        await _write(request.response, reply.status, reply.body, reply.contentType);
        if (request.method != 'GET' && reply.status < 300) revision++;
        if (reply.status == 200) await _remember(request.method, path, query, reply.body);
        if (_store.hasPending) flush();
        return;
      }
    } else {
      flush();
    }
    await _answerLocally(request, path, query, bytes, headers['authorization']);
  }

  Future<void> _answerLocally(
    HttpRequest request,
    String path,
    Map<String, String> query,
    Uint8List bytes,
    String? auth,
  ) async {
    Map<String, dynamic> body = const {};
    if (bytes.isNotEmpty && (request.headers.contentType?.mimeType ?? '') == 'application/json') {
      body = asMap(jsonDecode(utf8.decode(bytes)));
    }
    final local = await _store.handle(request.method, path, query, body, auth);
    if (local != null) {
      if (request.method != 'GET' && local.status < 300) revision++;
      return _write(request.response, local.status, utf8.encode(jsonEncode(local.body)), 'application/json');
    }
    if (request.method == 'GET') {
      final cached = await _store.cachedGet(path, query);
      if (cached != null) {
        return _write(request.response, 200, utf8.encode(jsonEncode(cached)), 'application/json');
      }
    }
    request.response.headers.set(hubOfflineHeader, '1');
    await _write(
      request.response,
      503,
      utf8.encode(jsonEncode({'success': false, 'message': 'لا يوجد اتصال بالسيرفر.'})),
      'application/json',
    );
  }

  Future<void> _write(HttpResponse response, int status, List<int> body, String? contentType) async {
    response.statusCode = status;
    if (contentType != null) response.headers.set('content-type', contentType);
    response.add(body);
    await response.close();
  }

  Future<void> _remember(String method, String path, Map<String, String> query, List<int> body) async {
    try {
      await _store.remember(method, path, query, jsonDecode(utf8.decode(body)));
    } catch (_) {
      // Not JSON: nothing to keep for offline use.
    }
  }

  // A till may still hold the local id of an order that has since been uploaded.
  String _mapPath(String path) => path
      .replaceAllMapped(
        _localOrder,
        (match) => '/pos/orders/${_store.serverIds[match.group(1)] ?? match.group(1)}',
      )
      .replaceAllMapped(
        _localKot,
        (match) => '/pos/kots/${_store.serverKotIds[match.group(1)] ?? match.group(1)}',
      );

  /// Null when TableTrack cannot be reached.
  Future<({int status, List<int> body, String? contentType})?> _send(
    String method,
    String path,
    Map<String, String> query,
    List<int> bytes,
    Map<String, String> headers,
  ) async {
    final upstream = _upstream();
    // No upstream means this till works without internet on purpose: answer from the hub.
    if (upstream.isEmpty) return null;
    try {
      final response = await _dio.request<List<int>>(
        '$upstream$path',
        data: bytes.isEmpty ? null : Stream.fromIterable([bytes]),
        queryParameters: query,
        options: Options(method: method, headers: {...headers, if (bytes.isNotEmpty) 'content-length': bytes.length}),
      );
      final status = response.statusCode ?? 500;
      if (status >= 300 && method != 'GET') {
        trace('hub $method $path -> $status body=${bytes.length}B'
            '${response.headers.value('location') == null ? '' : ' location=${response.headers.value('location')}'}');
      }
      return (
        status: response.statusCode ?? 500,
        body: response.data ?? const <int>[],
        contentType: response.headers.value('content-type'),
      );
    } on DioException catch (error) {
      if (error.response == null) return null;
      rethrow;
    }
  }

  /// Uploads the queued writes in the order they were made; stops at the first network failure.
  Future<void> flush() async {
    if (_flushing || !_store.hasPending) return;
    _flushing = true;
    try {
      while (_store.outbox.isNotEmpty) {
        final entry = _store.outbox.first;
        final done = await _replay(entry);
        if (!done) return;
        _store.outbox.removeAt(0);
        await _store.save();
      }
      await _store.settle();
    } catch (error) {
      trace('hub flush failed: $error');
    } finally {
      _flushing = false;
    }
  }

  Future<bool> _replay(Map<String, dynamic> entry) async {
    final path = '${entry['path']}';
    final local = _localOrder.firstMatch(path)?.group(1);
    if (local != null && _store.serverIds[local] == null) {
      return _fail(entry, 'The order this write belongs to was not uploaded.');
    }
    final localKot = _localKot.firstMatch(path)?.group(1);
    if (localKot != null && _store.serverKotIds[localKot] == null) {
      return _fail(entry, 'The kitchen ticket this write belongs to was not uploaded.');
    }
    final body = Map<String, dynamic>.from(asMap(entry['body']));
    final orderId = asInt(body['order_id']);
    if (orderId != null && orderId < 0) body['order_id'] = _store.serverIds['$orderId'];
    final requestedItems = body['order_item_ids'];
    if (requestedItems is List && requestedItems.isNotEmpty) {
      final mapped = [
        for (final id in requestedItems)
          if ((asInt(id) ?? 0) >= 0) id else ?_store.serverItemIds['$id'],
      ];
      // An empty list would send the whole order to the kitchen again.
      if (mapped.isEmpty) return true;
      body['order_item_ids'] = mapped;
    }
    final auth = asString(entry['auth']);
    final reply = await _send(
      '${entry['method']}',
      _mapPath(path),
      Map<String, String>.from(asMap(entry['query'])),
      utf8.encode(jsonEncode(body)),
      {
        'content-type': 'application/json',
        'accept': 'application/json',
        'authorization': ?auth,
      },
    );
    if (reply == null) return false;
    final decoded = _decode(reply.body);
    if (reply.status >= 300 || decoded['success'] == false) {
      return _fail(entry, asString(decoded['message']) ?? 'HTTP ${reply.status}');
    }
    // `POST /pos/orders` answers with the order at the top level, not under `data`.
    final data = decoded['data'] is Map ? asMap(decoded['data']) : decoded;
    final localItems = [for (final id in (entry['local_items'] as List? ?? const [])) '$id'];
    if (entry['local_id'] != null) {
      final serverId = asInt(asMap(data['order'])['id'] ?? data['id'] ?? data['order_id']);
      if (serverId == null) return _fail(entry, 'The server did not return the new order id.');
      _store.serverIds['${entry['local_id']}'] = serverId;
      await _mapCreatedItems(serverId, localItems, auth);
    } else if (entry['local_kot'] != null) {
      final serverKot = asInt(data['kot_id'] ?? data['id']);
      if (serverKot != null) _store.serverKotIds['${entry['local_kot']}'] = serverKot;
    } else if (data['added_items'] is List) {
      final added = data['added_items'] as List;
      for (var i = 0; i < localItems.length && i < added.length; i++) {
        _store.serverItemIds[localItems[i]] = asInt(added[i]);
      }
    }
    return true;
  }

  // The server keeps the order's lines in the order they were sent, so they pair up by position.
  Future<void> _mapCreatedItems(int serverId, List<String> localItems, String? auth) async {
    if (localItems.isEmpty) return;
    final reply = await _send('GET', '/pos/orders/$serverId', const {}, const [], {
      'accept': 'application/json',
      'authorization': ?auth,
    });
    if (reply == null) return;
    final data = asMap(_decode(reply.body)['data']);
    final ids = [
      for (final line in asMapList(data['items'] ?? data['order_items'])) ?asInt(line['id']),
    ]..sort();
    for (var i = 0; i < localItems.length && i < ids.length; i++) {
      _store.serverItemIds[localItems[i]] = ids[i];
    }
  }

  bool _fail(Map<String, dynamic> entry, String message) {
    trace('hub upload refused ${entry['method']} ${entry['path']}: $message');
    _store.failed.add({
      'method': entry['method'],
      'path': entry['path'],
      'message': message,
      'at': DateTime.now().toIso8601String(),
    });
    return true;
  }

  Map<String, dynamic> _decode(List<int> body) {
    try {
      return asMap(jsonDecode(utf8.decode(body)));
    } catch (_) {
      return const {};
    }
  }
}

// SUMMARY
// Gateway the main till runs for every till on the network: passes requests to TableTrack
// unchanged and remembers the answers, answers order, table and kitchen routes from the local order
// book when offline or while uploads are waiting, reports other routes as offline, and
// uploads the queued writes in order, mapping local order, line and kitchen ticket ids to the server's.
// Counts every successful write so the tills can refresh tables and orders straight away.
