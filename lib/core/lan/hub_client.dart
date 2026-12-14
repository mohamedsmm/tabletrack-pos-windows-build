import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import 'lan_models.dart';
import '../json.dart';

/// A branch till's side of the local network: finds the main till and talks to it.
class HubClient {
  HubClient() : _dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 4), receiveTimeout: const Duration(seconds: 6)));

  final Dio _dio;

  Future<List<FoundHub>> find({Duration wait = const Duration(seconds: 2)}) async {
    final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    socket.broadcastEnabled = true;
    final found = <String, FoundHub>{};
    socket.listen((event) {
      if (event != RawSocketEvent.read) return;
      final datagram = socket.receive();
      if (datagram == null) return;
      try {
        final reply = asMap(jsonDecode(utf8.decode(datagram.data)));
        final host = datagram.address.address;
        found[host] = FoundHub(
          name: asString(reply['name']) ?? host,
          address: 'http://$host:${asInt(reply['port']) ?? hubHttpPort}',
        );
      } catch (_) {
        // Another program on the port: not a main till.
      }
    });
    socket.send(utf8.encode(hubDiscoveryQuestion), InternetAddress('255.255.255.255'), hubDiscoveryPort);
    await Future<void>.delayed(wait);
    socket.close();
    return found.values.toList();
  }

  Future<({String token, String status, String name})> join(
    String address, {
    required String deviceId,
    required String alias,
  }) async {
    final reply = await _dio.post<dynamic>(
      '$address/hub/join',
      data: {'device_id': deviceId, 'alias': alias},
    );
    final body = asMap(reply.data);
    return (
      token: asString(body['token']) ?? '',
      status: asString(body['status']) ?? 'pending',
      name: asString(body['name']) ?? address,
    );
  }

  // The calls the restaurant phone reported after [after]; `last` primes a till that just started.
  Future<({int last, List<IncomingCall> calls})> calls(String address, String? token, int after) async {
    final reply = await _dio.get<dynamic>(
      '$address/hub/calls',
      queryParameters: {'after': after},
      options: Options(headers: {'x-hub-token': ?token}),
    );
    final body = asMap(reply.data);
    return (last: asInt(body['last']) ?? after, calls: asMapList(body['data']).map(IncomingCall.fromJson).toList());
  }

  // How many writes the main till has passed on; a new number means tables or orders changed somewhere.
  Future<int> revision(String address, String? token) async {
    final reply = await _dio.get<dynamic>('$address/hub/changes', options: Options(headers: {'x-hub-token': ?token}));
    return asInt(asMap(reply.data)['revision']) ?? 0;
  }

  /// The main till's verdict on this till; 'unreachable' when it does not answer.
  Future<String> status(String address, String token) async {
    try {
      final reply = await _dio.get<dynamic>(
        '$address/hub/status',
        options: Options(headers: {'x-hub-token': token}, validateStatus: (_) => true),
      );
      return asString(asMap(reply.data)['status']) ?? 'removed';
    } on DioException {
      return 'unreachable';
    }
  }
}

// SUMMARY
// Branch till network client: broadcasts to find main tills on the local network, joins one
// with this device's id and name, checks whether the main till approved, removed or lost it,
// reads the calls the restaurant phone reported and the main till's count of writes.
