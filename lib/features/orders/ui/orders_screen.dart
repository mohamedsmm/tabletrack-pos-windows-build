import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/arabic_date.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/providers.dart';
import '../domain/models.dart';
import 'orders_view.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final filter = ref.watch(ordersFilterProvider);
    final controller = ref.read(ordersFilterProvider.notifier);
    return Row(
      children: [
        Expanded(
          child: OrdersView(
            orders: orders.value ?? const [],
            loading: orders.isLoading,
            error: orders.hasError ? '${orders.error}' : null,
            filter: filter,
            onStatus: controller.setStatus,
            onSearch: controller.setSearch,
            onRefresh: () => ref.invalidate(ordersProvider),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 380,
          child: OrderDetailPanel(
            order: (orders.value ?? const []).isEmpty
                ? null
                : (orders.value ?? const []).first,
          ),
        ),
      ],
    );
  }
}

