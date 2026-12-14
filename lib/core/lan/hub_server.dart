import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'lan_models.dart';
import '../config/app_config.dart';
import '../db/kv_cache.dart';
import '../json.dart';
import 'hub_gateway.dart';
import 'hub_store.dart';


/// The main till's side of the local network: answers discovery broadcasts and
/// lets other tills join, then keeps track of who is approved and online.
class HubServer {
  HubServer(this._cache, this._upstream) : _store = HubStore(_cache) {
    _gateway = HubGateway(_store, _upstream);
  }

  final KvCache _cache;
  final String Function() _upstream;
  final HubStore _store;
  late final HubGateway _gateway;
  HttpServer? _http;
  final _calls = <IncomingCall>[];
  int _callSeq = 0;
  RawDatagramSocket? _udp;
  Timer? _uploads;
  String _name = '';
  final _changes = StreamController<void>.broadcast();

  static const _devicesKey = 'lan.devices';

  bool get isRunning => _http != null;
  int get pendingUploads => _store.outbox.length;
  List<Map<String, dynamic>> get refusedUploads => _store.failed;
  Stream<void> get changes => _changes.stream;

  Future<void> start(String name) async {
    _name = name;
    if (_http != null) return;
    await _store.load();
    _http = await HttpServer.bind(InternetAddress.anyIPv4, hubHttpPort);
    _uploads = Timer.periodic(const Duration(seconds: 20), (_) => _gateway.flush());
    _http!.listen(_handle);
    _udp = await RawDatagramSocket.bind(InternetAddress.anyIPv4, hubDiscoveryPort);
    _udp!.listen((event) {
      if (event != RawSocketEvent.read) return;
      final datagram = _udp?.receive();
      if (datagram == null) return;
      if (utf8.decode(datagram.data, allowMalformed: true) != hubDiscoveryQuestion) return;
      _udp?.send(
        utf8.encode(jsonEncode({'name': _name, 'port': hubHttpPort})),
        datagram.address,
        datagram.port,
      );
    });
  }

  Future<void> stop() async {
    _uploads?.cancel();
    await _http?.close(force: true);
    _udp?.close();
    _http = null;
    _udp = null;
  }

  Future<List<LanDevice>> devices() async =>
      asMapList(await _cache.read(_devicesKey)).map(LanDevice.fromJson).toList();

  Future<void> saveDevices(List<LanDevice> devices) async {
    await _cache.write(_devicesKey, [for (final device in devices) device.toJson()]);
    _changes.add(null);
  }

  Future<void> _handle(HttpRequest request) async {
    final path = request.uri.path;
    if (path.startsWith(AppConfig.apiSuffix)) {
      if (await _isTill(request)) {
        return _gateway.handle(request, path.substring(AppConfig.apiSuffix.length));
      }
      // 403, not 401: a 401 would sign the cashier out instead of saying the till is not approved.
      request.response.statusCode = 403;
      request.response.headers.contentType = ContentType.json;
      request.response.write(jsonEncode({'success': false, 'message': 'هذا الجهاز غير معتمد من الجهاز الرئيسي.'}));
      return request.response.close();
    }
    final response = request.response;
    response.headers.contentType = ContentType.json;
    try {
      final reply = await _route(request);
      response.statusCode = reply.status;
      response.write(jsonEncode(reply.body));
    } catch (error) {
      response.statusCode = 400;
      response.write(jsonEncode({'success': false, 'message': '$error'}));
    }
    await response.close();
  }

  Future<({int status, Map<String, dynamic> body})> _route(HttpRequest request) async {
    final path = request.uri.path;
    if (request.method == 'GET' && path == '/hub/info') {
      return (status: 200, body: {'success': true, 'name': _name});
    }
    if (request.method == 'POST' && path == '/hub/join') {
      final body = asMap(jsonDecode(await utf8.decoder.bind(request).join()));
      return _join(body, request.connectionInfo?.remoteAddress.address);
    }
    if (request.method == 'GET' && path == '/hub/status') {
      return _status(request.headers.value('x-hub-token'), request.connectionInfo?.remoteAddress.address);
    }
    if (request.method == 'POST' && path == '/hub/call') {
      final body = asMap(jsonDecode(await utf8.decoder.bind(request).join()));
      return _call(request.headers.value('x-hub-token'), asString(body['number']), asString(body['call_id']));
    }
    if (request.method == 'GET' && path == '/hub/changes') {
      if (!await _isTill(request)) return (status: 403, body: {'success': false, 'message': 'Not approved'});
      return (status: 200, body: {'success': true, 'revision': _gateway.revision});
    }
    if (request.method == 'GET' && path == '/hub/calls') {
      if (!await _isTill(request)) return (status: 403, body: {'success': false, 'message': 'Not approved'});
      final after = int.tryParse(request.uri.queryParameters['after'] ?? '') ?? 0;
      return (
        status: 200,
        body: {
          'success': true,
          'last': _callSeq,
          'data': [for (final call in _calls) if (call.id > after) call.toJson()],
        },
      );
    }
    return (status: 404, body: {'success': false, 'message': 'Not found'});
  }

  // A till asking again gets its own row back, so a restart never asks for a second approval.
  Future<({int status, Map<String, dynamic> body})> _join(
    Map<String, dynamic> body,
    String? address,
  ) async {
    final deviceId = asString(body['device_id']);
    if (deviceId == null || deviceId.isEmpty) {
      return (status: 422, body: {'success': false, 'message': 'device_id is required'});
    }
    final list = await devices();
    final index = list.indexWhere((device) => device.deviceId == deviceId);
    final device = index >= 0
        ? list[index].copyWith(
            status: list[index].status == 'removed' ? 'pending' : null,
            address: address,
            lastSeen: DateTime.now(),
          )
        : LanDevice(
            deviceId: deviceId,
            alias: asString(body['alias']) ?? deviceId,
            token: _newToken(),
            status: 'pending',
            address: address,
            lastSeen: DateTime.now(),
            kind: body['kind'] == 'phone' ? 'phone' : 'till',
          );
    if (index >= 0) {
      list[index] = device;
    } else {
      list.add(device);
    }
    await saveDevices(list);
    return (
      status: 200,
      body: {'success': true, 'token': device.token, 'status': device.status, 'name': _name},
    );
  }

  Future<({int status, Map<String, dynamic> body})> _status(String? token, String? address) async {
    final list = await devices();
    final index = list.indexWhere((device) => device.token == token);
    if (token == null || index < 0) {
      return (status: 401, body: {'success': false, 'status': 'removed'});
    }
    list[index] = list[index].copyWith(address: address, lastSeen: DateTime.now());
    await saveDevices(list);
    final device = list[index];
    final upstream = _upstream();
    return (
      status: 200,
      body: {
        'success': true,
        'status': device.status,
        'name': _name,
        // An approved phone learns here how to reach the server itself when it is off the restaurant Wi-Fi.
        if (device.isPhone && device.isApproved && device.callKey != null && upstream.isNotEmpty)
          'server': {'url': upstream, 'phone_key': device.callKey},
      },
    );
  }

  // The main till itself, or a till it approved.
  Future<bool> _isTill(HttpRequest request) async {
    if (request.connectionInfo?.remoteAddress.isLoopback ?? false) return true;
    final token = request.headers.value('x-hub-token');
    if (token == null) return false;
    return (await devices()).any((device) => device.token == token && device.isApproved && !device.isPhone);
  }

  // Only an approved phone may ring the tills.
  Future<({int status, Map<String, dynamic> body})> _call(String? token, String? number, String? callId) async {
    final list = await devices();
    final index = list.indexWhere((device) => device.token == token && device.isApproved && device.isPhone);
    if (token == null || index < 0) return (status: 403, body: {'success': false, 'message': 'Not approved'});
    final phone = localPhone(number ?? '');
    if (phone.length < 3 || phone.length > 20) {
      return (status: 422, body: {'success': false, 'message': 'A phone number is required'});
    }
    list[index] = list[index].copyWith(lastSeen: DateTime.now());
    await saveDevices(list);
    _calls.add(IncomingCall(id: ++_callSeq, number: phone, from: list[index].alias, at: DateTime.now(), callId: callId));
    if (_calls.length > 50) _calls.removeAt(0);
    return (status: 200, body: {'success': true});
  }

  String _newToken() {
    final random = Random.secure();
    return base64Url.encode(List<int>.generate(32, (_) => random.nextInt(256)));
  }
}

// SUMMARY
// Local network server run by the main till: answers discovery broadcasts with its name,
// registers tills that join (pending until approved), reports each till's status on its
// heartbeat, keeps the device list, serves the API gateway to itself and approved tills,
// uploading the writes taken offline every 20 seconds, tells every till how many writes it has passed
// so they refresh tables and orders, passes the calls the approved restaurant phone reports on to every till,
// and gives that phone the server address and its key so it can report calls over mobile data too.
