import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/ui/admin_dialogs.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/arabic_date.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/lan/lan_models.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../customers/data/customer_lookup.dart';
import '../../customers/domain/models.dart';
import '../../sale/controllers/sale_controller.dart';
import '../../sale/ui/delivery_dialog.dart';
import '../controllers/calls_controller.dart';

final callerProvider = FutureProvider.autoDispose.family<Customer?, String>((ref, phone) async {
  final services = ref.read(servicesProvider);
  try {
    return await findCustomerByPhone(services.api, KvCache(services.db), phone);
  } on ApiException {
    return null;
  }
});

class IncomingCallCard extends ConsumerWidget {
  const IncomingCallCard({super.key, required this.onOpenSale});

  final VoidCallback onOpenSale;

  Future<void> _startDelivery(BuildContext context, WidgetRef ref, IncomingCall call, Customer? found) async {
    // Starting a delivery empties the cart, so an order in progress must not vanish silently.
    if (ref.read(saleProvider).cart.isNotEmpty) {
      final replace = await askConfirm(
        context,
        title: 'في السلة طلب لم يُرسل بعد',
        message: 'بدء طلب التوصيل سيُفرغ السلة الحالية. أكمل الطلب الحالي أولًا إن كنت تحتاجه.',
        confirmLabel: 'إفراغ السلة والبدء',
      );
      if (!replace || !context.mounted) return;
    }
    final calls = ref.read(callsProvider.notifier);
    calls.dismiss(call);
    unawaited(calls.take(call));
    final sale = ref.read(saleProvider.notifier);
    sale.startDelivery(found ?? Customer(id: 0, name: '', phone: call.number));
    onOpenSale();
    final details = await askDeliveryDetails(context, ref.read(saleProvider));
    if (details == null) return;
    sale.setDelivery(details.customer, details.address, details.driver, details.fee);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calls = ref.watch(callsProvider);
    if (calls.isEmpty) return const SizedBox.shrink();
    final canOrder = ref.watch(sessionProvider).can('Create Order');
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final call in calls)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PopIn(
              key: ValueKey(call.key),
              child: _CallTile(
                call: call,
                onDismiss: () => ref.read(callsProvider.notifier).dismiss(call),
                onDelivery: canOrder ? (found) => _startDelivery(context, ref, call, found) : null,
              ),
            ),
          ),
      ],
    );
  }
}

class _CallTile extends ConsumerWidget {
  const _CallTile({required this.call, required this.onDismiss, required this.onDelivery});

  final IncomingCall call;
  final VoidCallback onDismiss;
  final void Function(Customer? found)? onDelivery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final caller = ref.watch(callerProvider(call.number));
    final customer = caller.value;
    final who = caller.isLoading
        ? 'جارٍ البحث عن العميل…'
        : customer == null
            ? 'رقم غير مسجّل'
            : customer.ordersCount > 0
                ? '${customer.name} · الطلبات السابقة: ${customer.ordersCount}'
                : customer.name;
    final addresses = customer?.addresses ?? const <CustomerAddress>[];
    final address = addresses.where((a) => a.isDefault).firstOrNull ?? addresses.firstOrNull;
    return Material(
      color: Colors.transparent,
      elevation: 8,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(R.tile),
      child: CardBox(
        width: 340,
        color: p.card,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: Palette.accent.withValues(alpha: 0.14), shape: BoxShape.circle),
                  child: Icon(Icons.phone_in_talk_rounded, color: Palette.accent, size: 21),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(call.number, textDirection: TextDirection.ltr, style: T.h3.copyWith(color: p.t1)),
                      Text(who, style: T.small.copyWith(color: customer == null ? p.t3 : p.t1), overflow: TextOverflow.ellipsis),
                      if (address != null)
                        Text(address.address, style: T.tiny.copyWith(color: p.t2, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
                      Text('مكالمة واردة · ${ArabicDate.clock(call.at)}', style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                      if (call.handledBy != null)
                        Text('يتابعها ${call.handledBy}', style: T.tiny.copyWith(color: Palette.accent, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                if (onDelivery != null) ...[
                  Expanded(
                    child: PrimaryButton(
                      label: 'طلب توصيل',
                      icon: Icons.delivery_dining_outlined,
                      height: 40,
                      fontSize: 13,
                      onTap: caller.isLoading ? null : () => onDelivery!(customer),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                GhostButton(label: 'تجاهل', height: 40, onTap: onDismiss),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// SUMMARY
// Card shown over any page while the restaurant phone rings: the caller's number, their saved
// name, past orders and address when the number is known, the cashier already following it up, and a button
// that claims the call and starts a delivery order with the delivery details asked for straight away.
