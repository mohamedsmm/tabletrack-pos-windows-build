import 'package:flutter/material.dart';
import '../../../core/api/api_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../orders/controllers/providers.dart';
import '../../orders/domain/models.dart';
import '../domain/models.dart';
import '../../../app/providers.dart';
import '../data/delivery_repository.dart';
import 'delivery_view.dart';

class DeliveryScreen extends ConsumerWidget {
  const DeliveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(deliveryOrdersProvider);
    final executives = ref.watch(deliveryExecutivesProvider);
    return Row(
      children: [
        Expanded(
          child: DeliveryView(
            orders: orders.value ?? const [],
            executives: executives.value ?? const [],
            loading: orders.isLoading && !orders.hasValue,
            error: orders.hasError ? cashierMessage(orders.error) : null,
            onRefresh: () {
              ref.invalidate(deliveryOrdersProvider);
              ref.invalidate(deliveryExecutivesProvider);
            },
            onAssign: (order) => _assign(context, ref, order, executives.value ?? const []),
            onDispatch: (order) => _move(ref, order),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 360,
          child: CouriersPanel(executives: executives.value ?? const []),
        ),
      ],
    );
  }

  // The column decides the step: from the kitchen it waits for a courier, on the road it is delivered.
  Future<void> _move(WidgetRef ref, PosOrder order) {
    final onRoad = const ['on_the_way', 'out_for_delivery', 'picked_up', 'dispatched']
        .contains((order.deliveryStatus ?? '').toLowerCase());
    return _send(ref, (repo) => repo.setStatus(order.id, onRoad ? 'delivered' : 'ready_for_pickup'));
  }

  Future<void> _assign(BuildContext context, WidgetRef ref, PosOrder order, List<DeliveryExecutive> executives) async {
    final courier = await showDialog<DeliveryExecutive>(
      context: context,
      builder: (_) => _CourierPicker(executives: [for (final e in executives) if (e.isAvailable) e]),
    );
    if (courier == null) return;
    await _send(ref, (repo) async {
      final queued = await repo.assign(order.id, executiveId: courier.id);
      return await repo.setStatus(order.id, 'out_for_delivery') || queued;
    });
  }

  Future<void> _send(WidgetRef ref, Future<bool> Function(DeliveryRepository repo) call) async {
    final services = ref.read(servicesProvider);
    try {
      if (await call(DeliveryRepository(services.api, null, services.sync))) {
        ref.read(noticeProvider.notifier).show('لا يوجد اتصال: حُفظ التغيير على الجهاز ويُرسل تلقائيًا عند عودة الاتصال.');
      }
    } on ApiException catch (error) {
      ref.read(noticeProvider.notifier).show(cashierMessage(error), isError: true);
    }
    ref.invalidate(deliveryOrdersProvider);
    ref.invalidate(deliveryExecutivesProvider);
  }
}

class _CourierPicker extends StatelessWidget {
  const _CourierPicker({required this.executives});

  final List<DeliveryExecutive> executives;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      child: SizedBox(
        width: 380,
        child: Panel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('اختر الطيار', style: T.h2.copyWith(color: p.t1)),
              const SizedBox(height: 12),
              if (executives.isEmpty)
                Text('لا يوجد طيار متاح الآن.', style: T.small.copyWith(color: p.t4)),
              for (final courier in executives)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: SoftButton(
                    label: courier.phone.isEmpty ? courier.name : '${courier.name} · ${courier.phone}',
                    icon: Icons.delivery_dining_outlined,
                    expand: true,
                    onTap: () => Navigator.of(context).pop(courier),
                  ),
                ),
              const SizedBox(height: 6),
              SoftButton(label: 'إلغاء', onTap: () => Navigator.of(context).pop()),
            ],
          ),
        ),
      ),
    );
  }
}

