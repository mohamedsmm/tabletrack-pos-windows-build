import 'package:flutter/material.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/feedback/alerts_watcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/arabic_date.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../orders/controllers/providers.dart';
import '../../../app/providers.dart';
import '../data/kitchen_repository.dart';
import '../domain/models.dart';
import 'kitchen_view.dart';

class KitchenScreen extends ConsumerWidget {
  const KitchenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    watchKitchenReady(ref);
    final kots = ref.watch(kitchenProvider);
    return KitchenView(
      tickets: kots.value ?? const [],
      loading: kots.isLoading && !kots.hasValue,
      error: kots.hasError ? cashierMessage(kots.error) : null,
      onRefresh: () => ref.invalidate(kitchenProvider),
      onAdvance: ref.read(sessionProvider).can('Manage KOT') ? (ticket) => _advance(ref, ticket) : null,
    );
  }

  // New → cooking → ready → served, the order the dashboard's kitchen screen moves a ticket.
  Future<void> _advance(WidgetRef ref, Kot ticket) async {
    final status = ticket.status.toLowerCase();
    final next = ticket.isReady
        ? 'served'
        : (status == 'in_kitchen' || status == 'cooking' || status == 'preparing')
            ? 'food_ready'
            : 'in_kitchen';
    final services = ref.read(servicesProvider);
    try {
      if (await KitchenRepository(services.api, null, services.sync).setStatus(ticket.id, next)) {
        ref.read(noticeProvider.notifier).show('لا يوجد اتصال: حُفظ التغيير على الجهاز ويُرسل تلقائيًا عند عودة الاتصال.');
      }
    } on ApiException catch (error) {
      ref.read(noticeProvider.notifier).show(cashierMessage(error), isError: true);
    }
    ref.invalidate(kitchenProvider);
  }
}

