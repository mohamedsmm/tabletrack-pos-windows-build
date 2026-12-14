import '../../../core/api/api_client.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

/// The till's side of "ask the owner": open a request, poll it, cancel it.
///
/// The answer comes back as the same approval token the manager PIN produces, so the
/// operation that needs it does not care which way the approval arrived.
class ApprovalsRepository {
  ApprovalsRepository(this._api);

  final ApiClient _api;

  Future<PosPolicy> policies() async =>
      PosPolicy.fromJson(asMap(await _api.get('/pos/policies')));

  Future<ApprovalRequest> create({
    required String action,
    required num amount,
    int? orderId,
    String? reason,
    Map<String, dynamic>? meta,
  }) async {
    final data = await _api.post(
      '/pos/approval-requests',
      body: {
        'action': action,
        'amount': amount,
        if (orderId != null) 'order_id': orderId,
        if (reason != null && reason.isNotEmpty) 'reason': reason,
        if (meta != null) 'meta': meta,
      },
      withMachine: true,
    );

    return ApprovalRequest.fromJson(asMap(data));
  }

  Future<ApprovalRequest> show(String uuid) async =>
      ApprovalRequest.fromJson(
        asMap(await _api.get('/pos/approval-requests/$uuid', withMachine: true)),
      );

  Future<ApprovalRequest> cancel(String uuid) async =>
      ApprovalRequest.fromJson(
        asMap(
          await _api.delete('/pos/approval-requests/$uuid', withMachine: true),
        ),
      );
}
