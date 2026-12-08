import 'package:flutter/material.dart';
import '../../../core/api/api_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../orders/controllers/providers.dart';
import '../../orders/domain/models.dart';
import '../data/refund_repository.dart';
import '../domain/models.dart';
import 'refund_view.dart';

final refundReasonsProvider = FutureProvider.autoDispose<List<RefundReason>>((ref) async {
  final services = ref.read(servicesProvider);
  return RefundRepository(services.api).reasons();
});

final returnableProvider =
    FutureProvider.autoDispose.family<List<ReturnableItem>, int>((ref, orderId) async {
  final services = ref.read(servicesProvider);
  return RefundRepository(services.api).returnableItems(orderId);
});

class RefundScreen extends ConsumerStatefulWidget {
  const RefundScreen({super.key});

  @override
  ConsumerState<RefundScreen> createState() => _RefundScreenState();
}

class _RefundScreenState extends ConsumerState<RefundScreen> {
  int? _orderId;

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final reasons = ref.watch(refundReasonsProvider);
    final list = orders.value?.orders ?? const <PosOrder>[];
    PosOrder? selected;
    for (final order in list) {
      if (order.id == _orderId) selected = order;
    }
    selected ??= list.isEmpty ? null : list.first;
    return Row(
      children: [
        Expanded(
          child: RefundListView(
            orders: list,
            selectedId: selected?.id,
            onSelect: (order) => setState(() => _orderId = order.id),
            loading: orders.isLoading && !orders.hasValue,
            error: orders.hasError ? cashierMessage(orders.error) : null,
            onRefresh: () => ref.invalidate(ordersProvider),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 380,
          child: RefundPanel(
            order: selected,
            reasons: reasons.value ?? const [],
          ),
        ),
      ],
    );
  }
}

