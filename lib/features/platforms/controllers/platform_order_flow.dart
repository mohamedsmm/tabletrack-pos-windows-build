import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/platforms_repository.dart';
import '../domain/models.dart';
import 'providers.dart';

enum PlatformStep { accept, ready, deliver }

PlatformStep? platformNextStep(PlatformOrder order) => switch (order.status) {
      'pending' || 'accepted' || 'confirmed' => PlatformStep.accept,
      'processing' => PlatformStep.ready,
      'handover' when order.storeDelivers || order.isPickup => PlatformStep.deliver,
      _ => null,
    };

String platformStepLabel(PlatformStep step) => switch (step) {
      PlatformStep.accept => 'مراجعة وقبول',
      PlatformStep.ready => 'الطلب جاهز',
      PlatformStep.deliver => 'تم التسليم للعميل',
    };

class PlatformOrderFlow {
  PlatformOrderFlow(this._repository);

  final PlatformsRepository _repository;

  Future<void> accept(PlatformOrder order, int minutes) async {
    // Twista refuses a store confirmation on orders its own courier confirms, so those go straight to the kitchen.
    if (order.status == 'pending' && (order.storeDelivers || order.isPickup)) {
      await _repository.setStatus(order.id, 'confirmed');
    }
    await _repository.setStatus(order.id, 'processing', processingTime: minutes);
  }

  Future<void> ready(PlatformOrder order) => _repository.setStatus(order.id, 'handover');

  Future<void> deliver(PlatformOrder order, {String? otp}) => _repository.setStatus(order.id, 'delivered', otp: otp);

  Future<void> reject(PlatformOrder order, String reason) =>
      _repository.setStatus(order.id, 'canceled', reason: reason);
}

final platformOrderFlowProvider = Provider((ref) => PlatformOrderFlow(ref.read(platformsRepositoryProvider)));

// SUMMARY
// Moves a delivery-platform order along the steps Twista accepts from a store: accept with a preparation time, ready
// for pickup, handed to the customer when the restaurant delivers or the customer picks up, or rejected with a reason
// while it is still new.
