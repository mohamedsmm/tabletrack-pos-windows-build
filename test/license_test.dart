import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/license/license.dart';

Future<({String token, String publicKey, String payloadJson})> _signed({
  int restaurantId = 7,
  String? machine,
  String state = 'active',
  required int validUntil,
  int issuedAt = 1765000000,
}) async {
  final payload = {
    'v': 1,
    'restaurant_id': restaurantId,
    'machine': machine,
    'state': state,
    'package': 'pro',
    'expires_at': validUntil,
    'grace_days': 7,
    'valid_until': validUntil,
    'issued_at': issuedAt,
    'restaurant_name': 'مطعم الاختبار',
  };
  final payloadJson = jsonEncode(payload);
  // The server signs the base64url payload text exactly as sent.
  final encoded = base64Url.encode(utf8.encode(payloadJson));
  final keyPair = await Ed25519().newKeyPair();
  final signature = await Ed25519().sign(utf8.encode(encoded), keyPair: keyPair);
  final publicKey = base64.encode((await keyPair.extractPublicKey()).bytes);
  final token = '$encoded.${base64Url.encode(signature.bytes)}';
  return (token: token, publicKey: publicKey, payloadJson: payloadJson);
}

void main() {
  const service = LicenseService();

  test('verifies a correctly signed token', () async {
    final signed = await _signed(validUntil: 1796000000);
    final payload = await service.verify(signed.token, publicKey: signed.publicKey);
    expect(payload, isNotNull);
    expect(payload!.restaurantId, 7);
    expect(payload.restaurantName, 'مطعم الاختبار');
  });

  test('rejects a token whose payload changed after signing', () async {
    final signed = await _signed(validUntil: 1796000000);
    final parts = signed.token.split('.');
    final tamperedPayload = base64Url.encode(
      utf8.encode(signed.payloadJson.replaceFirst('"restaurant_id":7', '"restaurant_id":8')),
    );
    final tampered = '$tamperedPayload.${parts[1]}';
    expect(await service.verify(tampered, publicKey: signed.publicKey), isNull);
  });

  test('rejects a malformed token', () async {
    expect(await service.verify('not-a-token', publicKey: 'AAAA'), isNull);
  });

  group('device rules', () {
    test('refuses a licence for another restaurant', () async {
      final signed = await _signed(restaurantId: 7, validUntil: 1796000000);
      final payload = await service.verify(signed.token, publicKey: signed.publicKey);
      final check = service.check(
        payload: payload!,
        restaurantId: 9,
        machinePublicId: null,
        now: DateTime.fromMillisecondsSinceEpoch(1765000000 * 1000),
      );
      expect(check.verdict, LicenseVerdict.wrongRestaurant);
    });

    test('refuses a licence for another machine', () async {
      final signed = await _signed(machine: 'POS-AAA', validUntil: 1796000000);
      final payload = await service.verify(signed.token, publicKey: signed.publicKey);
      final check = service.check(
        payload: payload!,
        restaurantId: 7,
        machinePublicId: 'POS-BBB',
        now: DateTime.fromMillisecondsSinceEpoch(1765000000 * 1000),
      );
      expect(check.verdict, LicenseVerdict.wrongMachine);
    });

    test('flags a clock that moved behind the last server time', () async {
      final signed = await _signed(validUntil: 1796000000);
      final payload = await service.verify(signed.token, publicKey: signed.publicKey);
      final serverTime = DateTime.fromMillisecondsSinceEpoch(1765000000 * 1000);
      final check = service.check(
        payload: payload!,
        restaurantId: 7,
        machinePublicId: null,
        now: serverTime.subtract(const Duration(hours: 3)),
        lastSeenServerTime: serverTime,
      );
      expect(check.verdict, LicenseVerdict.clockRollback);
    });

    test('expires once valid_until has passed', () async {
      final signed = await _signed(validUntil: 1765000000);
      final payload = await service.verify(signed.token, publicKey: signed.publicKey);
      final check = service.check(
        payload: payload!,
        restaurantId: 7,
        machinePublicId: null,
        now: DateTime.fromMillisecondsSinceEpoch((1765000000 + 60) * 1000),
      );
      expect(check.verdict, LicenseVerdict.expired);
    });

    test('locks a suspended subscription', () async {
      final signed = await _signed(state: 'locked', validUntil: 1796000000);
      final payload = await service.verify(signed.token, publicKey: signed.publicKey);
      final check = service.check(
        payload: payload!,
        restaurantId: 7,
        machinePublicId: null,
        now: DateTime.fromMillisecondsSinceEpoch(1765000000 * 1000),
      );
      expect(check.verdict, LicenseVerdict.locked);
    });

    test('accepts a good licence inside its window', () async {
      final signed = await _signed(validUntil: 1796000000);
      final payload = await service.verify(signed.token, publicKey: signed.publicKey);
      final check = service.check(
        payload: payload!,
        restaurantId: 7,
        machinePublicId: null,
        now: DateTime.fromMillisecondsSinceEpoch(1765000000 * 1000),
      );
      expect(check.verdict, LicenseVerdict.valid);
    });
  });
}
