import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../orders/domain/models.dart';
import '../domain/models.dart';

class DeliveryView extends StatelessWidget {
  const DeliveryView({
    super.key,
    required this.orders,
    required this.onRefresh,
    this.loading = false,
    this.error,
  });

  final List<PosOrder> orders;
  final VoidCallback onRefresh;
  final bool loading;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final preparing = orders
        .where((o) => (o.deliveryStatus ?? 'preparing') == 'preparing')
        .toList();
    final ready = orders
        .where((o) => (o.deliveryStatus ?? '') == 'ready_for_pickup')
        .toList();
    final onWay = orders
        .where((o) => (o.deliveryStatus ?? '') == 'out_for_delivery')
        .toList();

    return Panel(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('التوصيل', style: T.h1.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text('اليوم · ${orders.length} طلب توصيل',
                      style: T.small.copyWith(color: p.t4)),
                ],
              ),
              const Spacer(),
              SoftButton(label: 'تحديث', icon: Icons.refresh, height: 42, onTap: onRefresh),
            ],
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(error!, style: T.small.copyWith(color: p.bad)),
            ),
          const SizedBox(height: 12),
          Expanded(
            child: loading && orders.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _DeliveryColumn(
                          title: 'في المطبخ',
                          tone: PillTone.info,
                          orders: preparing,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DeliveryColumn(
                          title: 'جاهز · بانتظار طيار',
                          tone: PillTone.warn,
                          orders: ready,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DeliveryColumn(
                          title: 'في الطريق',
                          tone: PillTone.accent,
                          orders: onWay,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryColumn extends StatelessWidget {
  const _DeliveryColumn({required this.title, required this.tone, required this.orders});

  final String title;
  final PillTone tone;
  final List<PosOrder> orders;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return CardBox(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                StatusPill(label: title, tone: tone, dot: true),
                const Spacer(),
                Text('${orders.length}', style: T.small.copyWith(color: p.t4)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: orders.isEmpty
                ? const EmptyState(message: 'لا طلبات.', icon: Icons.delivery_dining_outlined)
                : ListView.separated(
                    itemCount: orders.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return Panel(
                        radius: 18,
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Text(order.displayNumber,
                                    style: T.label.copyWith(color: p.t1)),
                                const Spacer(),
                                Text(order.customerName ?? '',
                                    style: T.tiny.copyWith(color: p.t4)),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(order.deliveryAddress ?? 'بدون عنوان',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                MoneyText(order.total,
                                    style: T.money.copyWith(fontSize: 15), symbol: true),
                                const Spacer(),
                                StatusPill(
                                  label: order.isPaid ? 'مدفوع' : 'دفع عند الاستلام',
                                  tone: order.isPaid ? PillTone.good : PillTone.warn,
                                  fontSize: 10.5,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SoftButton(
                              label: tone == PillTone.accent ? 'تم التسليم' : 'تعيين طيار',
                              height: 40,
                              expand: true,
                              active: tone == PillTone.warn,
                              onTap: () {},
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class CouriersPanel extends StatelessWidget {
  const CouriersPanel({super.key, required this.executives});

  final List<DeliveryExecutive> executives;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final totalCash =
        executives.fold(0, (sum, e) => sum + e.cashCollected.minor);
    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('الطيارين', style: T.h1.copyWith(color: p.t1)),
              const Spacer(),
              Text('${executives.length}', style: T.small.copyWith(color: p.t4)),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: executives.isEmpty
                ? const EmptyState(message: 'لا يوجد طيارون مسجلون.')
                : ListView.separated(
                    itemCount: executives.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final courier = executives[index];
                      return CardBox(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            Avatar(initial: courier.name.substring(0, 1), size: 38),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(courier.name,
                                      style: T.small.copyWith(color: p.t1)),
                                  Text(
                                    '${courier.deliveriesToday} رحلات اليوم',
                                    style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            StatusPill(
                              label: courier.statusLabel,
                              tone: courier.isAvailable
                                  ? PillTone.good
                                  : courier.isOnDelivery
                                      ? PillTone.info
                                      : PillTone.neutral,
                              fontSize: 10.5,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 10),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionLabel('تسوية نقدية'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('المطلوب تسليمه', style: T.small.copyWith(color: p.t4)),
                    const Spacer(),
                    MoneyText(Money(totalCash),
                        style: T.moneyBig.copyWith(fontSize: 20), symbol: true),
                  ],
                ),
                const SizedBox(height: 10),
                PrimaryButton(label: 'اعتماد التسوية', height: 46, expand: true, onTap: () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

