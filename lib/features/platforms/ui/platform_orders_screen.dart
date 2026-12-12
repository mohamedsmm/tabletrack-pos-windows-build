import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/providers.dart';
import '../domain/models.dart';
import '../controllers/platform_order_flow.dart';
import 'platform_badge.dart';
import 'platform_order_actions.dart';
import 'platform_order_panel.dart';

class PlatformOrdersScreen extends ConsumerWidget {
  const PlatformOrdersScreen({super.key, this.onOpenLinks});

  final VoidCallback? onOpenLinks;

  static const _lanes = <(PlatformLane, String, Color)>[
    (PlatformLane.incoming, 'جديدة', Color(0xFFF0A32C)),
    (PlatformLane.kitchen, 'في المطبخ', Color(0xFF8B5CF6)),
    (PlatformLane.ready, 'جاهزة للاستلام', Color(0xFF2FA36B)),
    (PlatformLane.out, 'مع المندوب', Color(0xFF3B82F6)),
  ];

  static const _doneLane = (PlatformLane.done, 'منتهية', Color(0xFF8A8F98));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final online = ref.watch(connectivityProvider);
    final links = ref.watch(platformLinksProvider).value ?? const <PlatformLink>[];
    final orders = ref.watch(platformOrdersProvider);
    final list = orders.value ?? const <PlatformOrder>[];
    final active = links.where((link) => link.isActive).toList();
    final wholeDay = ref.watch(platformWholeDayProvider);
    final open = list.where((order) => order.lane != PlatformLane.done).length;
    final selectedId = ref.watch(platformSelectedOrderProvider);
    final selected = list.where((order) => order.id == selectedId).firstOrNull;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _board(context, ref, p, online, orders, list, active, wholeDay, open, selectedId)),
        const SizedBox(width: 12),
        PlatformOrderPanel(order: selected),
      ],
    );
  }

  Widget _board(
    BuildContext context,
    WidgetRef ref,
    Palette p,
    bool online,
    AsyncValue<List<PlatformOrder>> orders,
    List<PlatformOrder> list,
    List<PlatformLink> active,
    bool wholeDay,
    int open,
    int? selectedId,
  ) {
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
                    '${wholeDay ? '${list.length} طلب اليوم · $open مفتوح' : '$open طلب مفتوح'} · فلوس المنصة لا تدخل الدرج، إلا الكاش الذي يحصّله المطعم بنفسه',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                  ),
                ],
              ),
              const Spacer(),
              _ScopeTabs(
                wholeDay: wholeDay,
                onPick: (value) => ref.read(platformWholeDayProvider.notifier).set(value),
              ),
              const SizedBox(width: 12),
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
          Expanded(child: _body(context, ref, orders, list, active.isEmpty, wholeDay, selectedId)),
        ],
      ),
    );
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<PlatformOrder>> orders,
    List<PlatformOrder> list,
    bool noLinks,
    bool wholeDay,
    int? selectedId,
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
        for (final (index, lane) in [..._lanes, if (wholeDay) _doneLane].indexed) ...[
          if (index > 0) const SizedBox(width: 12),
          Expanded(
            child: _Lane(
              title: lane.$2,
              color: lane.$3,
              orders: list.where((order) => order.lane == lane.$1).toList(),
              selectedId: selectedId,
              onOpen: (order) => ref.read(platformSelectedOrderProvider.notifier).select(order.id),
              onStep: (order) => runPlatformStep(context, ref, order),
            ),
          ),
        ],
      ],
    );
  }
}

class _ScopeTabs extends StatelessWidget {
  const _ScopeTabs({required this.wholeDay, required this.onPick});

  final bool wholeDay;
  final ValueChanged<bool> onPick;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: p.w05, borderRadius: BorderRadius.circular(14)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _tab(p, 'المفتوحة', !wholeDay, () => onPick(false)),
          const SizedBox(width: 4),
          _tab(p, 'كل اليوم', wholeDay, () => onPick(true)),
        ],
      ),
    );
  }

  Widget _tab(Palette p, String label, bool active, VoidCallback onTap) => Tappable(
        onTap: onTap,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? Palette.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: T.label.copyWith(color: active ? Palette.onAccent : p.t4, fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      );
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
  const _Lane({
    required this.title,
    required this.color,
    required this.orders,
    required this.selectedId,
    required this.onOpen,
    required this.onStep,
  });

  final String title;
  final Color color;
  final List<PlatformOrder> orders;
  final int? selectedId;
  final ValueChanged<PlatformOrder> onOpen;
  final ValueChanged<PlatformOrder> onStep;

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
                    itemBuilder: (_, index) => _OrderCard(
                      order: orders[index],
                      selected: orders[index].id == selectedId,
                      onTap: () => onOpen(orders[index]),
                      onStep: () => onStep(orders[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.selected, required this.onTap, required this.onStep});

  final PlatformOrder order;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onStep;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final age = order.receivedAt == null ? null : DateTime.now().difference(order.receivedAt!).inMinutes;
    final step = platformNextStep(order);
    return CardBox(
      padding: const EdgeInsets.all(12),
      radius: R.chip,
      color: selected ? Palette.accent.withValues(alpha: 0.10) : null,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PlatformBadge(provider: order.provider, size: 24),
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
          if (step != null) ...[
            const SizedBox(height: 10),
            PrimaryButton(label: platformStepLabel(step), height: 42, fontSize: 14, onTap: onStep),
          ],
        ],
      ),
    );
  }
}

// SUMMARY
// «طلبات التطبيقات» page: the delivery-platform orders in lanes (new, in the kitchen, ready, with the courier, and
// finished when the whole day is shown), a switch between open orders and the whole day, the linked platforms, and a
// note that these orders need the internet; each card carries its next step, and tapping one shows it in the side panel.
