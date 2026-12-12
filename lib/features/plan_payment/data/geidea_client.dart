import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/json.dart';
import '../domain/plan_payment_models.dart';

class GeideaFailure implements Exception {
  const GeideaFailure(this.message);

  final String? message;
}

class GeideaClient {
  GeideaClient(this._session)
      : _dio = Dio(BaseOptions(
          baseUrl: _session.host,
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 40),
          headers: {
            'authorization': 'Basic ${base64Encode(utf8.encode('${_session.publicKey}:${_session.apiPassword}'))}',
            'content-type': 'application/json',
            'accept': 'application/json',
          },
          // Geidea refuses with its own codes in the body; those are read below.
          validateStatus: (status) => status != null && status < 500,
        ));

  final CardSession _session;
  final Dio _dio;

  Future<BankChallenge> authenticate(CardDetails card, String language) async {
    final initiated = await _post('/pgw/api/v6/direct/authenticate/initiate', {
      'sessionId': _session.sessionId,
      'cardNumber': card.number,
      'ReturnUrl': _session.returnUrl,
      'callbackUrl': _session.callbackUrl,
      'paymentOperation': 'Pay',
      'cardOnFile': false,
      'amount': _session.amount,
      'currency': 'EGP',
      'source': 'MobileApp',
      'deviceIdentification': {'language': language},
    });
    final orderId = asString(initiated['orderId']);
    if (orderId == null) throw GeideaFailure(_message(initiated));

    final payer = await _post('/pgw/api/v6/direct/authenticate/payer', {
      'sessionId': _session.sessionId,
      'orderId': orderId,
      'callbackUrl': _session.callbackUrl,
      'cardOnFile': false,
      'paymentOperation': 'Pay',
      'paymentMethod': card.toGeidea(),
      'deviceIdentification': {'language': language},
      'browser': 'Flutter SDK',
      'timeZone': -120,
      'source': 'MobileApp',
    });
    final threeDSecureId = asString(payer['threeDSecureId']);
    final html = asString(payer['redirectHtml']) ?? asString(payer['htmlBodyContent']);
    if (!_approved(payer) || threeDSecureId == null || html == null) throw GeideaFailure(_message(payer));

    return BankChallenge(
      orderId: orderId,
      threeDSecureId: threeDSecureId,
      // The bank pages target frames this window does not have, so they load in the window itself.
      html: html.replaceAll('target="redirectTo3ds1Frame"', 'target="_top"').replaceAll('target="challengeFrame"', 'target="_top"'),
    );
  }

  /// Charges the card after the bank confirmed the holder. Returns Geidea's order id.
  Future<String> pay(CardDetails card, BankChallenge challenge) async {
    final paid = await _post('/pgw/api/v2/direct/pay', {
      'orderId': challenge.orderId,
      'threeDSecureId': challenge.threeDSecureId,
      'sessionId': _session.sessionId,
      'paymentOperation': 'Pay',
      'paymentMethod': card.toGeidea(),
      'returnUrl': _session.returnUrl,
      'source': 'MobileApp',
    });
    final orderId = asString(asMap(paid['order'])['orderId']);
    if (!_approved(paid) || orderId == null) throw GeideaFailure(_message(paid));
    return orderId;
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, Object?> body) async {
    try {
      final response = await _dio.post<Object?>(path, data: body);
      return asMap(response.data);
    } on DioException {
      throw const GeideaFailure(null);
    }
  }

  bool _approved(Map<String, dynamic> body) => body['responseCode'] == '000' || body['responseCode'] == '00000';

  String? _message(Map<String, dynamic> body) =>
      asString(body['detailedResponseMessage']) ?? asString(body['responseMessage']) ?? asString(body['title']);
}

// SUMMARY
// Talks to Geidea for one card payment on the session our server opened: starts the bank check,
// sends the card for the holder's confirmation and returns the bank page to show, then charges the
// card once the bank confirmed and returns Geidea's order id.
