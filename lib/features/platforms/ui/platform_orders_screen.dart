import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/providers.dart';
import '../domain/models.dart';
import 'platform_order_dialog.dart';

class PlatformOrdersScreen extends ConsumerWidget {
  const PlatformOrdersScreen({super.key, this.onOpenLinks});

  final VoidCallback? onOpenLinks;

  static const _lanes = <(PlatformLane, String, Color)>[
    (PlatformLane.incoming, 'جديدة', Color(0xFFF0A32C)),
    (PlatformLane.kitchen, 'في المطبخ', Color(0xFF8B5CF6)),
    (PlatformLane.ready, 'جاهزة للاستلام', Color(0xFF2FA36B)),
    (PlatformLane.out, 'مع المندوب', Color(0xFF3B82F6)),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final online = ref.watch(connectivityProvider);
    final links = ref.watch(platformLinksProvider).value ?? const <PlatformLink>[];
    final orders = ref.watch(platformOrdersProvider);
    final list = orders.value ?? const <PlatformOrder>[];
    final active = links.where((link) => link.isActive).toList();

    return CardBox(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('طلبات التطبيقات', style: T.h2.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text(
                    '${list.length} طلب مفتوح · فلوس المنصة لا تدخل الدرج، إلا الكاش الذي يحصّله المطعم بنفسه',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                  ),
                ],
              ),
              const Spacer(),
              for (final link in active) ...[
                StatusPill(label: '${link.providerName} · متصل', tone: PillTone.good, dot: true),
                const SizedBox(width: 8),
              ],
              if (ref.watch(sessionProvider).can('Manage Settings'))
                SoftButton(
                  label: active.isEmpty ? 'ربط تطبيق' : 'ربط التطبيقات',
                  icon: Icons.link,
                  height: 40,
                  onTap: onOpenLinks,
                ),
            ],
          ),
          const SizedBox(height: 10),
          _InternetNote(online: online),
          const SizedBox(height: 12),
          Expanded(child: _body(context, ref, p, orders, list, active.isEmpty, online)),
        ],
      ),
    );
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    Palette p,
    AsyncValue<List<PlatformOrder>> orders,
    List<PlatformOrder> list,
    bool noLinks,
    bool online,
  ) {
    if (noLinks && list.isEmpty) {
      return const EmptyState(
        message: 'لا يوجد تطبيق مربوط. اربط متجرك على تويستا من «ربط التطبيقات» لتصل طلباته هنا.',
        icon: Icons.link_off,
      );
    }
    if (orders.isLoading && !orders.hasValue) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }
    if (orders.hasError && !orders.hasValue) {
      return EmptyState(message: cashierMessage(orders.error), icon: Icons.wifi_off);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, lane) in _lanes.indexed) ...[
          if (index > 0) const SizedBox(width: 12),
          Expanded(
            child: _Lane(
              title: lane.$2,
              color: lane.$3,
              orders: list.where((order) => order.lane == lane.$1).toList(),
              onOpen: (order) => showDialog<void>(
                context: context,
                builder: (_) => PlatformOrderDialog(orderId: order.id),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _InternetNote extends StatelessWidget {
  const _InternetNote({required this.online});

  final bool online;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final text = online
        ? 'طلبات التطبيقات تصل ما دام الإنترنت متصلًا. إذا انقطع، استقبلها من تطبيق المنصة، والبيع في المطعم يستمر كالمعتاد.'
        : 'لا يوجد اتصال بالإنترنت. استقبل الطلبات الآن من تطبيق المنصة، وستظهر هنا عند عودة الاتصال.';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: online ? p.w04 : p.bad.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(R.chip),
      ),
      child: Row(
        children: [
          Icon(online ? Icons.wifi : Icons.wifi_off, size: 18, color: online ? p.t3 : p.bad),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: T.small.copyWith(color: online ? p.t3 : p.bad))),
        ],
      ),
    );
  }
}

class _Lane extends StatelessWidget {
  const _Lane({required this.title, required this.color, required this.orders, required this.onOpen});

  final String title;
  final Color color;
  final List<PlatformOrder> orders;
  final ValueChanged<PlatformOrder> onOpen;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: p.w03, borderRadius: BorderRadius.circular(R.tile)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text(title, style: T.label.copyWith(color: p.t1)),
              const Spacer(),
              Text('${orders.length}', style: T.small.copyWith(color: p.t4)),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: orders.isEmpty
                ? Center(child: Text('لا توجد طلبات', style: T.small.copyWith(color: p.t5)))
                : ListView.separated(
                    itemCount: orders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) => _OrderCard(order: orders[index], onTap: () => onOpen(orders[index])),
                  ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final PlatformOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final age = order.receivedAt == null ? null : DateTime.now().difference(order.receivedAt!).inMinutes;
    return CardBox(
      padding: const EdgeInsets.all(12),
      radius: R.chip,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              StatusPill(label: order.providerName, tone: PillTone.warn),
              const SizedBox(width: 8),
              Text('#${order.externalId}', style: T.label.copyWith(color: p.t1)),
              const Spacer(),
              if (age != null) Text('${age < 0 ? 0 : age} د', style: T.tiny.copyWith(color: p.t4)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${order.customerName} · ${order.itemsCount} صنف',
                  style: T.small.copyWith(color: p.t2),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              MoneyText(order.total, style: T.label.copyWith(color: p.t1)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              StatusPill(
                label: order.paymentLabel,
                tone: order.cashToDrawer ? PillTone.accent : PillTone.neutral,
                fontSize: 11,
              ),
              StatusPill(label: order.deliveryLabel, tone: PillTone.info, fontSize: 11),
              if (order.hasUnmapped) const StatusPill(label: 'صنف غير مربوط', tone: PillTone.bad, fontSize: 11),
            ],
          ),
        ],
      ),
    );
  }
}

// SUMMARY
// «طلبات التطبيقات» page: the open delivery-platform orders in four lanes (new, in the kitchen, ready, with the
// courier), the linked platforms, and a note that these orders need the internet; tapping an order opens it.
