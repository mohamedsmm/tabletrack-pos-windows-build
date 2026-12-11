import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/admin_dialogs.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/providers.dart';
import '../domain/models.dart';

class PlatformOrderDialog extends ConsumerWidget {
  const PlatformOrderDialog({super.key, required this.orderId});

  final int orderId;

  Future<void> _move(BuildContext context, WidgetRef ref, String status, {String? reason}) async {
    final notice = ref.read(noticeProvider.notifier);
    if (!ref.read(sessionProvider).can('Update Order')) {
      notice.show('لا تملك صلاحية تنفيذ هذا الإجراء.', isError: true);
      return;
    }
    try {
      await ref.read(platformsRepositoryProvider).setStatus(orderId, status, reason: reason);
      notice.show('تم تحديث الطلب.', isSuccess: true);
      if (context.mounted) Navigator.of(context).pop();
    } on ApiException catch (error) {
      notice.show(error.displayMessage, isError: true);
    }
    ref.invalidate(platformOrdersProvider);
  }

  Future<void> _reject(BuildContext context, WidgetRef ref) async {
    final reason = await askText(context, title: 'رفض الطلب', label: 'سبب الرفض');
    if (reason == null || reason.trim().isEmpty || !context.mounted) return;
    await _move(context, ref, 'canceled', reason: reason.trim());
  }

  (String, String)? _next(PlatformOrder order) => switch (order.status) {
        'pending' || 'accepted' => ('confirmed', 'قبول الطلب'),
        'confirmed' => ('processing', 'بدء التحضير'),
        'processing' => ('handover', 'جاهز للاستلام'),
        'handover' when order.storeDelivers || order.isPickup => ('delivered', 'تم التسليم'),
        _ => null,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final orders = ref.watch(platformOrdersProvider).value ?? const <PlatformOrder>[];
    final order = orders.where((order) => order.id == orderId).firstOrNull;
    if (order == null) return const SizedBox.shrink();
    final next = _next(order);
    // The server refuses to accept an order whose items are not linked to the menu.
    final blocked = order.hasUnmapped && next?.$1 == 'confirmed';
    return AdminDialog(
      title: '${order.providerName} · #${order.externalId}',
      actionLabel: next?.$2 ?? 'إغلاق',
      width: 520,
      onAction: blocked
          ? null
          : next == null
              ? () => Navigator.of(context).pop()
              : () => _move(context, ref, next.$1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(order.customerName, style: T.h3.copyWith(color: p.t1)),
          if (order.customerPhone != null) Text(order.customerPhone!, style: T.small.copyWith(color: p.t3)),
          if (order.address != null) Text(order.address!, style: T.small.copyWith(color: p.t3)),
          const SizedBox(height: 10),
          for (final line in order.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${line.quantity}×', style: T.label.copyWith(color: p.t1)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          line.name,
                          style: T.small.copyWith(
                            color: order.unmappedItemIds.contains(line.itemId) ? p.bad : p.t1,
                          ),
                        ),
                        if (line.extras != null) Text(line.extras!, style: T.tiny.copyWith(color: p.t4)),
                      ],
                    ),
                  ),
                  MoneyText(line.price * line.quantity, style: T.small.copyWith(color: p.t2)),
                ],
              ),
            ),
          if (order.note != null) Text('ملاحظة: ${order.note}', style: T.small.copyWith(color: p.t3)),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('الإجمالي', style: T.label.copyWith(color: p.t1)),
              const Spacer(),
              MoneyText(order.total, style: T.label.copyWith(color: p.t1)),
            ],
          ),
          const SizedBox(height: 8),
          Text('${order.paymentLabel} · ${order.deliveryLabel}', style: T.small.copyWith(color: p.t3)),
          if (blocked) ...[
            const SizedBox(height: 8),
            Text('بعض الأصناف غير مربوطة بالمنيو. اربطها من «ربط التطبيقات» ثم اقبل الطلب.',
                style: T.small.copyWith(color: p.bad)),
          ],
          if (order.status == 'pending') ...[
            const SizedBox(height: 12),
            GhostButton(label: 'رفض الطلب', icon: Icons.close, height: 40, onTap: () => _reject(context, ref)),
          ],
        ],
      ),
    );
  }
}

// SUMMARY
// Details of one delivery-platform order: customer, lines with their extras, total, who holds the money and who
// delivers, with the button that moves it to its next step, rejection with a reason, and a warning for unlinked items.
