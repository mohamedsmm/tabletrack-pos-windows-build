import 'package:flutter/material.dart';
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

class RefundScreen extends ConsumerWidget {
  const RefundScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final reasons = ref.watch(refundReasonsProvider);
    final list = orders.value ?? const <PosOrder>[];
    final selected = list.isEmpty ? null : list.first;
    return Row(
      children: [
        Expanded(
          child: RefundListView(
            orders: list,
            loading: orders.isLoading,
            error: orders.hasError ? '${orders.error}' : null,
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

