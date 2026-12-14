import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/arabic_date.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/platform_order_flow.dart';
import '../domain/models.dart';
import 'platform_badge.dart';
import 'platform_order_actions.dart';

class PlatformOrderPanel extends ConsumerWidget {
  const PlatformOrderPanel({super.key, required this.order});

  final PlatformOrder? order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final order = this.order;
    return CardBox(
      width: 380,
      padding: const EdgeInsets.all(20),
      child: order == null
          ? Center(child: Text('اختر طلبًا لعرض تفاصيله.', style: T.small.copyWith(color: p.t5)))
          : _details(context, ref, p, order),
    );
  }

  Widget _details(BuildContext context, WidgetRef ref, Palette p, PlatformOrder order) {
    final step = platformNextStep(order);
    final (statusLabel, statusTone) = _status(order.status);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            PlatformBadge(provider: order.provider, size: 46),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('طلب ${order.providerName}', style: T.h3.copyWith(color: p.t1)),
                  Text('رقم المنصة #${order.externalId}', style: T.small.copyWith(color: p.t4)),
                ],
              ),
            ),
            StatusPill(label: statusLabel, tone: statusTone),
          ],
        ),
        const SizedBox(height: 14),
        Expanded(
          child: ListView(
            children: [
              _InfoBox(rows: [
                ('العميل', order.customerName),
                if (order.customerPhone != null) ('الهاتف', order.customerPhone!),
                if (order.address != null) ('العنوان', order.address!),
                if (order.receivedAt != null) ('وصل الساعة', ArabicDate.clockMeridiem(order.receivedAt!.toLocal())),
                ('وقت التحضير', order.processingMinutes == null ? 'لم يُحدد بعد' : '${order.processingMinutes} دقيقة'),
                ('التوصيل', order.deliveryLabel),
              ]),
              if (order.hasUnmapped) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: p.bad.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
                  child: Text(
                    'الأصناف المكتوبة بالأحمر غير مربوطة بالمنيو، فلا يُقبل الطلب حتى تربطها من «ربط التطبيقات».',
                    style: T.small.copyWith(color: p.bad, height: 1.6),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              for (final line in order.lines) _LineRow(line: line, unmapped: order.unmappedItemIds.contains(line.itemId)),
              if (order.note != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('ملاحظة العميل: ${order.note}', style: T.small.copyWith(color: p.t3)),
                ),
              const SizedBox(height: 12),
              Divider(color: p.w12, height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('الإجمالي', style: T.label.copyWith(color: p.t1)),
                  const Spacer(),
                  MoneyText(order.total, style: T.h2.copyWith(color: p.t1)),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: StatusPill(
                  label: order.paymentLabel,
                  tone: order.cashToDrawer ? PillTone.warn : PillTone.good,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (step != null)
          PrimaryButton(
            label: platformStepLabel(step),
            height: 54,
            onTap: () => runPlatformStep(context, ref, order),
          )
        else if (order.status == 'handover')
          Text('بانتظار مندوب ${order.providerName} لاستلام الطلب.',
              textAlign: TextAlign.center, style: T.small.copyWith(color: p.t4)),
        if (order.canReject) ...[
          const SizedBox(height: 8),
          GhostButton(label: 'رفض الطلب', height: 48, onTap: () => rejectPlatformOrder(context, ref, order)),
        ],
      ],
    );
  }

  (String, PillTone) _status(String status) => switch (status) {
        'pending' || 'accepted' || 'confirmed' => ('جديد', PillTone.warn),
        'processing' => ('في المطبخ', PillTone.accent),
        'handover' => ('جاهز للاستلام', PillTone.good),
        'picked_up' => ('مع المندوب', PillTone.info),
        'delivered' => ('تم التسليم', PillTone.good),
        'canceled' || 'failed' => ('ملغي', PillTone.bad),
        _ => ('مسترد', PillTone.neutral),
      };
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: p.w06)),
      child: Column(
        spacing: 6,
        children: [
          for (final (label, value) in rows)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: T.small.copyWith(color: p.t4)),
                const SizedBox(width: 12),
                Expanded(child: Text(value, textAlign: TextAlign.end, style: T.small.copyWith(color: p.t1))),
              ],
            ),
        ],
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.line, required this.unmapped});

  final PlatformOrderLine line;
  final bool unmapped;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 28),
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: p.w05, borderRadius: BorderRadius.circular(9)),
            child: Text('${line.quantity}', style: T.label.copyWith(color: p.t1)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.name,
                  style: T.label.copyWith(color: unmapped ? p.bad : p.t1, fontWeight: unmapped ? FontWeight.w600 : null),
                ),
                if (line.extras != null) Text(line.extras!, style: T.tiny.copyWith(color: p.t4)),
              ],
            ),
          ),
          MoneyText(line.price * line.quantity, style: T.small.copyWith(color: p.t2)),
        ],
      ),
    );
  }
}

// SUMMARY
// Side panel with the picked delivery-platform order: platform and number, its step, customer, arrival and
// preparation time, who delivers, the lines with unlinked items in red, total and who holds the money, with the
// button for its next step and rejection while it is still new.
