import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/db/database.dart';
import 'package:tabletrack_pos/core/db/kv_cache.dart';
import 'package:tabletrack_pos/core/lan/hub_client.dart';
import 'package:tabletrack_pos/core/lan/hub_server.dart';
import 'package:tabletrack_pos/core/lan/lan_models.dart';
import 'package:tabletrack_pos/features/calls/controllers/calls_controller.dart';

void main() {
  late PosDatabase db;
  late HubServer server;
  const hub = 'http://127.0.0.1:$hubHttpPort';
  const upstream = 'https://pos.example/api/application-integration';

  setUp(() async {
    db = PosDatabase.memory();
    server = HubServer(KvCache(db), () => upstream);
    await server.start('Main till');
  });

  tearDown(() async {
    await server.stop();
    await db.close();
  });

  Future<(int, Map<String, dynamic>)> send(String method, String path, {String? token, Map<String, dynamic>? body}) async {
    final client = HttpClient();
    final request = await client.openUrl(method, Uri.parse('$hub$path'));
    if (token != null) request.headers.set('x-hub-token', token);
    if (body != null) request.write(jsonEncode(body));
    final response = await request.close();
    final text = await utf8.decoder.bind(response).join();
    client.close();
    return (response.statusCode, Map<String, dynamic>.from(jsonDecode(text) as Map));
  }

  test('phone numbers are kept the way customers are saved', () {
    expect(localPhone('+20 100 123 4567'), '01001234567');
    expect(localPhone('00201001234567'), '01001234567');
    expect(localPhone('01001234567'), '01001234567');
  });

  test('only an approved phone rings the tills', () async {
    final (_, joined) = await send('POST', '/hub/join', body: {'device_id': 'p1', 'alias': 'Hotline', 'kind': 'phone'});
    final token = joined['token'] as String;
    expect(joined['status'], 'pending');

    final (refused, _) = await send('POST', '/hub/call', token: token, body: {'number': '+201001234567'});
    expect(refused, 403);

    final devices = await server.devices();
    expect(devices.single.isPhone, true);
    await server.saveDevices([devices.single.copyWith(status: 'approved')]);

    final (accepted, _) = await send('POST', '/hub/call', token: token, body: {'number': '+201001234567'});
    expect(accepted, 200);
    final (empty, _) = await send('POST', '/hub/call', token: token, body: {'number': ''});
    expect(empty, 422);

    final reply = await HubClient().calls(hub, null, 0);
    expect(reply.last, 1);
    expect(reply.calls.single.number, '01001234567');
    expect(reply.calls.single.from, 'Hotline');
    expect((await HubClient().calls(hub, null, 1)).calls, isEmpty);

  });
  test('the call id the phone sends reaches the tills', () async {
    final (_, joined) = await send('POST', '/hub/join', body: {'device_id': 'p1', 'alias': 'Hotline', 'kind': 'phone'});
    await server.saveDevices([(await server.devices()).single.copyWith(status: 'approved')]);

    await send('POST', '/hub/call', token: joined['token'] as String, body: {'number': '01001234567', 'call_id': 'c-77'});

    expect((await HubClient().calls(hub, null, 0)).calls.single.callId, 'c-77');
  });

  test('only an approved phone with a key learns how to reach the server', () async {
    final (_, joined) = await send('POST', '/hub/join', body: {'device_id': 'p1', 'alias': 'Hotline', 'kind': 'phone'});
    final token = joined['token'] as String;

    final (_, pending) = await send('GET', '/hub/status', token: token);
    expect(pending.containsKey('server'), false);

    final phone = (await server.devices()).single;
    await server.saveDevices([phone.copyWith(status: 'approved')]);
    final (_, noKey) = await send('GET', '/hub/status', token: token);
    expect(noKey.containsKey('server'), false);

    await server.saveDevices([phone.copyWith(status: 'approved', callAccess: (id: 9, key: 'cp_secret'))]);
    final (_, approved) = await send('GET', '/hub/status', token: token);
    expect(approved['server'], {'url': upstream, 'phone_key': 'cp_secret'});

    await server.saveDevices([(await server.devices()).single.copyWith(status: 'removed', clearCallAccess: true)]);
    final (_, removed) = await send('GET', '/hub/status', token: token);
    expect(removed.containsKey('server'), false);
    expect((await server.devices()).single.callKey, isNull);
  });

  test('a till never hands a phone key to another till', () async {
    final (_, joined) = await send('POST', '/hub/join', body: {'device_id': 't2', 'alias': 'Till 2'});
    await server.saveDevices([(await server.devices()).single.copyWith(status: 'approved', callAccess: (id: 1, key: 'cp_x'))]);

    final (_, status) = await send('GET', '/hub/status', token: joined['token'] as String);
    expect(status.containsKey('server'), false);
  });

  group('a call that arrives on Wi-Fi and over data', () {
    final now = DateTime.now();
    IncomingCall lan(String? callId, {String number = '01001234567', int id = 1}) =>
        IncomingCall(id: id, number: number, from: 'Hotline', at: now, callId: callId);
    IncomingCall fromServer(String callId, {String number = '01001234567', String? handledBy}) =>
        IncomingCall.fromServer({'id': 40, 'call_id': callId, 'number': number, 'started_at': now.toUtc().toIso8601String(), if (handledBy != null) 'handled_by': {'id': 3, 'name': handledBy}});

    test('is shown once and keeps the server id for the claim', () {
      final first = showCall(const [], lan('c-1'));
      final second = showCall(first.calls, fromServer('c-1'));
      expect(first.isNew, true);
      expect(second.isNew, false);
      expect(second.calls.single.serverId, 40);
    });

    test('shows who took it when the server says so', () {
      final shown = showCall(const [], lan('c-1')).calls;
      expect(showCall(shown, fromServer('c-1', handledBy: 'Sara')).calls.single.handledBy, 'Sara');
    });

    test('from an older phone without an id matches on the number', () {
      final shown = showCall(const [], lan(null)).calls;
      expect(showCall(shown, fromServer('c-9', number: '+201001234567')).calls, hasLength(1));
      expect(showCall(shown, fromServer('c-9', number: '01009999999')).calls, hasLength(2));
    });

    test('two different calls stay two cards, and only the latest three are kept', () {
      var shown = const <IncomingCall>[];
      for (var i = 0; i < 4; i++) {
        shown = showCall(shown, lan('c-$i', id: i, number: '0100000000$i')).calls;
      }
      expect(shown.map((call) => call.callId), ['c-3', 'c-2', 'c-1']);
    });
  });
}

// SUMMARY
// Tests for incoming calls: numbers kept in the local Egyptian form, a phone that must be approved
// before its calls reach the tills, the call id passed on, the server key handed only to an approved
// phone, and one card for a call that arrives both on the restaurant Wi-Fi and over mobile data.
