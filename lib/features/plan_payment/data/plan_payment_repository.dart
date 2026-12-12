import '../../../core/api/api_client.dart';
import '../../../core/json.dart';
import '../domain/plan_payment_models.dart';

class PlanPaymentRepository {
  PlanPaymentRepository(this._api);

  final ApiClient _api;

  Future<List<PayablePlan>> plans() async {
    final body = asMap(await _api.get('/platform/subscription/plans'));
    return asMapList(body['packages']).map(PayablePlan.fromJson).whereType<PayablePlan>().toList();
  }

  Future<CardSession> openCard({required int planId, required bool annual, required String language}) async {
    final body = await _api.post('/platform/subscription/card', body: {
      'package_id': planId,
      'annual': annual,
      'lang': language,
    });
    return CardSession.fromJson(asMap(body));
  }

  Future<void> confirm(int paymentId, String geideaOrderId) =>
      _api.post('/platform/subscription/payments/$paymentId/confirm', body: {'order_id': geideaOrderId});
}

// SUMMARY
// The server side of a plan payment: lists the plans that can be paid by card, opens a card session
// for the chosen plan and period, and asks the server to confirm a finished payment with Geidea.
