import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/db/database.dart';
import 'package:tabletrack_pos/core/db/kv_cache.dart';
import 'package:tabletrack_pos/core/lan/hub_client.dart';
import 'package:tabletrack_pos/core/lan/hub_server.dart';
import 'package:tabletrack_pos/core/lan/lan_models.dart';

void main() {
  late PosDatabase db;
  late HubServer server;
  const hub = 'http://127.0.0.1:$hubHttpPort';

  setUp(() async {
    db = PosDatabase.memory();
    server = HubServer(KvCache(db), () => '');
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
}

// SUMMARY
// Tests for incoming calls on the local network: numbers kept in the local Egyptian form, and a
// phone that must be approved before its calls reach the tills.
