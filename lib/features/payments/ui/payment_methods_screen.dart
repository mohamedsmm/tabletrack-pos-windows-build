import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/json.dart';
import '../data/local_payment_methods.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';

/// طرق الدفع من جدول الجهاز، ويُحدَّث من السيرفر لما يرد.
final paymentMethodsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) async {
    final services = ref.read(servicesProvider);
    return LocalPaymentMethods(services.db, services.api).load();
  },
);

class PaymentMethodsScreen extends ConsumerWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final methods = ref.watch(paymentMethodsProvider);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('طرق الدفع', style: T.h1.copyWith(color: p.t1)),
          const SizedBox(height: 4),
          Text(
            'هذه الطرق تظهر في شاشة الدفع. تفعيلها وإيقافها من لوحة التحكم.',
            style: T.small.copyWith(color: p.t4),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: methods.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => EmptyState(message: 'تعذّر تحميل طرق الدفع: $error'),
              data: (list) => list.isEmpty
                  ? const EmptyState(message: 'لا توجد طرق دفع مفعّلة.')
                  : ListView.separated(
                      itemCount: list.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 6),
                      itemBuilder: (context, index) {
                        final method = list[index];
                        return CardBox(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              Icon(Icons.payments_outlined, size: 18, color: p.t3),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  asString(method['name']) ?? asString(method['key']) ?? '',
                                  style: T.small.copyWith(color: p.t1),
                                ),
                              ),
                              if (asBool(method['is_due']))
                                const StatusPill(label: 'آجل', tone: PillTone.warn),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// SUMMARY
// Read-only list of the payment methods the server offers at checkout, marking
// the ones that leave the bill due.
