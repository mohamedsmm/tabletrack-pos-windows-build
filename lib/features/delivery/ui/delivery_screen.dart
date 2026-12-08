import 'package:flutter/material.dart';
import '../../../core/api/api_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../orders/controllers/providers.dart';
import '../../orders/domain/models.dart';
import '../domain/models.dart';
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
}

