import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/features/plan_payment/data/geidea_client.dart';
import 'package:tabletrack_pos/features/plan_payment/domain/plan_payment_models.dart';
import 'package:tabletrack_pos/features/plan_payment/ui/card_formatters.dart';

TextEditingValue _type(TextInputFormatter formatter, String before, String after) =>
    formatter.formatEditUpdate(TextEditingValue(text: before), TextEditingValue(text: after));

void main() {
  test('only priced plans in Egyptian pounds can be paid by card', () {
    final egp = {'code': 'EGP'};
    expect(PayablePlan.fromJson({'id': 1, 'name': 'Pro', 'monthly_price': 300, 'annual_price': 3000, 'currency': egp})?.priceFor(annual: true), 3000);
    expect(PayablePlan.fromJson({'id': 2, 'name': 'Free', 'is_free': true, 'monthly_price': 0, 'currency': egp}), isNull);
    expect(PayablePlan.fromJson({'id': 3, 'name': 'USD', 'monthly_price': 10, 'currency': {'code': 'USD'}}), isNull);
    final lifetime = PayablePlan.fromJson({'id': 4, 'name': 'Forever', 'package_type': 'lifetime', 'price': 9000, 'currency': egp})!;
    expect(lifetime.isLifetime, true);
    expect(lifetime.priceFor(annual: false), 9000);
  });

  test('card number and expiry are typed in their usual shape', () {
    expect(_type(const CardNumberFormatter(), '', '4111111111111111').text, '4111 1111 1111 1111');
    expect(_type(const CardExpiryFormatter(), '1', '12').text, '12/');
    expect(_type(const CardExpiryFormatter(), '12/', '12').text, '12');
    expect(_type(const CardExpiryFormatter(), '12/2', '12/279').text, '12/27');
  });

  test('the card goes to Geidea on the server session, and the charge follows the bank check', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final calls = <String, Map<String, dynamic>>{};
    String? auth;
    server.listen((request) async {
      auth = request.headers.value('authorization');
      final body = jsonDecode(await utf8.decoder.bind(request).join()) as Map<String, dynamic>;
      calls[request.uri.path] = body;
      final reply = switch (request.uri.path) {
        '/pgw/api/v6/direct/authenticate/initiate' => {'responseCode': '000', 'orderId': 'G-1'},
        '/pgw/api/v6/direct/authenticate/payer' => {'responseCode': '000', 'threeDSecureId': '3DS', 'redirectHtml': '<form target="challengeFrame"></form>'},
        _ => {'responseCode': '000', 'order': {'orderId': 'G-1'}},
      };
      request.response.headers.contentType = ContentType.json;
      request.response.write(jsonEncode(reply));
      await request.response.close();
    });

    final session = CardSession(
      paymentId: 7, amount: 300, sessionId: 'S1', callbackUrl: 'https://x/cb', returnUrl: 'https://x/geidea/plan/finish?payment=7',
      host: 'http://127.0.0.1:${server.port}', publicKey: 'pk', apiPassword: 'pw',
    );
    const card = CardDetails(number: '4111111111111111', month: 12, year: 27, cvv: '123', holder: 'MO SAMIR');
    final client = GeideaClient(session);
    final challenge = await client.authenticate(card, 'ar');
    expect(challenge.html, contains('target="_top"'));
    expect(await client.pay(card, challenge), 'G-1');
    await server.close(force: true);

    expect(auth, 'Basic ${base64Encode(utf8.encode('pk:pw'))}');
    expect(calls['/pgw/api/v6/direct/authenticate/initiate']!['sessionId'], 'S1');
    expect(calls['/pgw/api/v6/direct/authenticate/payer']!['paymentMethod'], {
      'cardNumber': '4111111111111111', 'cardholderName': 'MO SAMIR', 'cvv': '123', 'expiryDate': {'month': 12, 'year': 27},
    });
    expect(calls['/pgw/api/v2/direct/pay']!['threeDSecureId'], '3DS');
  });

  test('a refusal from Geidea carries its reason', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      await utf8.decoder.bind(request).join();
      request.response.headers.contentType = ContentType.json;
      request.response.write(jsonEncode({'responseCode': '999', 'detailedResponseMessage': 'Card declined'}));
      await request.response.close();
    });
    final client = GeideaClient(CardSession(
      paymentId: 1, amount: 1, sessionId: 'S', callbackUrl: '', returnUrl: '', host: 'http://127.0.0.1:${server.port}', publicKey: 'pk', apiPassword: 'pw',
    ));
    await expectLater(
      client.authenticate(const CardDetails(number: '4111111111111111', month: 1, year: 30, cvv: '123', holder: 'A B'), 'ar'),
      throwsA(isA<GeideaFailure>().having((failure) => failure.message, 'message', 'Card declined')),
    );
    await server.close(force: true);
  });
}

// SUMMARY
// Tests for paying a plan by card: which plans can be paid, the card number and expiry shapes, the
// exact requests sent to Geidea on the server's session, and a refusal reaching the screen with its reason.
