import 'package:flutter/material.dart';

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
    this.onAssign,
    this.onDispatch,
    this.executives = const [],
  });

  final List<PosOrder> orders;
  final VoidCallback onRefresh;
  final bool loading;
  final String? error;
  final ValueChanged<PosOrder>? onAssign;
  final ValueChanged<PosOrder>? onDispatch;
  final List<DeliveryExecutive> executives;

  static const _kitchen = ['preparing', 'in_kitchen', 'pending', 'confirmed'];
  static const _waiting = ['ready_for_pickup', 'ready', 'food_ready'];
  static const _road = [
    'on_the_way',
    'out_for_delivery',
    'picked_up',
    'dispatched',
  ];

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final kitchen = <PosOrder>[];
    final waiting = <PosOrder>[];
    final road = <PosOrder>[];
    for (final order in orders) {
      final status = (order.deliveryStatus ?? '').toLowerCase();
      if (_road.contains(status)) {
        road.add(order);
      } else if (_waiting.contains(status)) {
        waiting.add(order);
      } else {
        kitchen.add(order);
      }
    }
    final available = executives.where((e) => e.isAvailable).length;
    final pilotCash =
        executives.fold<int>(0, (sum, e) => sum + e.cashCollected.minor);
    final roadAges = road
        .where((o) => o.createdAt != null)
        .map((o) {
          final value = DateTime.now().difference(o.createdAt!).inMinutes;
          return value < 0 ? 0 : value;
        })
        .toList();
    final average = roadAges.isEmpty
        ? 0
        : (roadAges.reduce((a, b) => a + b) / roadAges.length).round();

    return CardBox(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _kpi(p, 'طيارين متاحين', '$available'),
              const SizedBox(width: 8),
              _kpi(p, 'في الطريق', '${road.length}'),
              const SizedBox(width: 8),
              _kpi(p, 'نقدية مع الطيارين', _money(pilotCash)),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('التوصيل', style: T.h2.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text('${orders.length} طلب · متوسط وقت التوصيل $average د',
                      style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                : error != null
                    ? EmptyState(message: error!, icon: Icons.wifi_off)
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                              child: _column(context, p, 'في المطبخ', kitchen,
                                  const Color(0xFF8B5CF6), 0)),
                          const SizedBox(width: 12),
                          Expanded(
                              child: _column(
                                  context,
                                  p,
                                  'جاهز بانتظار طيار',
                                  waiting,
                                  const Color(0xFFF0A32C),
                                  1)),
                          const SizedBox(width: 12),
                          Expanded(
                              child: _column(context, p, 'في الطريق', road,
                                  const Color(0xFF2FA36B), 2)),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  String _money(int minor) {
    final whole = (minor / 100).toStringAsFixed(2);
    return '$whole ج.م';
  }

  Widget _kpi(Palette p, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(R.chip),
        border: Border.all(color: p.w06),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
          const SizedBox(height: 2),
          Num(value,
              style: T.label.copyWith(
                  color: p.t1, fontSize: 13, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _column(BuildContext context, Palette p, String label, List<PosOrder> rows,
      Color dot, int stage) {
    return Container(
      decoration: BoxDecoration(
        color: p.bg,
        borderRadius: BorderRadius.circular(R.panel),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(label,
                  style: T.label.copyWith(
                      color: p.t1, fontSize: 12.5, fontWeight: FontWeight.w700)),
              const Spacer(),
              Num('${rows.length}',
                  style: T.label.copyWith(color: p.t3, fontSize: 12.5)),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: rows.isEmpty
                ? Center(
                    child: EmptyState(
                        message: 'لا طلبات هنا.', icon: Icons.delivery_dining),
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        for (final order in rows)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _DeliveryCard(
                              order: order,
                              stage: stage,
                              onAssign: () => onAssign?.call(order),
                              onDispatch: () => onDispatch?.call(order),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryCard extends StatefulWidget {
  const _DeliveryCard({
    required this.order,
    required this.stage,
    required this.onAssign,
    required this.onDispatch,
  });

  final PosOrder order;
  final int stage;
  final VoidCallback onAssign;
  final VoidCallback onDispatch;

  @override
  State<_DeliveryCard> createState() => _DeliveryCardState();
}

class _DeliveryCardState extends State<_DeliveryCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final order = widget.order;
    final created = order.createdAt;
    final minutes = created == null ? 0 : DateTime.now().difference(created).inMinutes;
    final age = minutes < 0 ? 0 : minutes;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(R.card),
          border: Border.all(color: _hover ? p.w14 : p.w06, width: _hover ? 1.2 : 1),
          boxShadow: _hover
              ? [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4)),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: (age >= 20
                            ? const Color(0xFFE85D3D)
                            : age >= 10
                                ? const Color(0xFFF0A32C)
                                : const Color(0xFF2FA36B))
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Num('$age د',
                      style: T.tiny.copyWith(
                          color: age >= 20
                              ? const Color(0xFFC7401F)
                              : age >= 10
                                  ? const Color(0xFFB87A16)
                                  : const Color(0xFF1F7A50),
                          fontSize: 10,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    [
                      if (order.source != null) order.source!,
                      '#${order.orderNumber}',
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
                  ),
                ),
                Text(
                  order.isPaid ? 'مدفوع للمنصة' : 'دفع عند الاستلام',
                  style: T.tiny.copyWith(
                      color: order.isPaid ? p.t4 : const Color(0xFFC97A16),
                      fontSize: 10,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(order.customerName ?? 'عميل',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: T.label.copyWith(
                    color: p.t1, fontSize: 12.5, fontWeight: FontWeight.w700)),
            if (order.deliveryAddress != null)
              Text(order.deliveryAddress!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
            const SizedBox(height: 6),
            Row(
              children: [
                MoneyText(order.total,
                    style: T.money.copyWith(fontSize: 13), symbol: true),
                const Spacer(),
                Text('${order.itemsCount} أصناف',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 10)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: p.w06, shape: BoxShape.circle),
                  child: Icon(Icons.person_outline, size: 12, color: p.t4),
                ),
                const SizedBox(width: 6),
                Text('لم يُعيَّن طيار',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
              ],
            ),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: widget.stage == 1 ? widget.onAssign : widget.onDispatch,
              child: Container(
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.stage == 2 ? p.t1 : Palette.accent,
                  borderRadius: BorderRadius.circular(R.chip),
                ),
                child: Text(
                  widget.stage == 0
                      ? 'تم التسليم للطيار'
                      : widget.stage == 1
                          ? 'تعيين طيار'
                          : 'تم التسليم',
                  style: T.label.copyWith(
                      color: widget.stage == 2 ? p.bg : Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The pilots rail: who is available, what each one carries, and the cash
/// settlement form for the selected pilot.
class CouriersPanel extends StatefulWidget {
  const CouriersPanel({super.key, required this.executives});

  final List<DeliveryExecutive> executives;

  @override
  State<CouriersPanel> createState() => _CouriersPanelState();
}

class _CouriersPanelState extends State<CouriersPanel> {
  int? _selectedId;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final rows = widget.executives;
    DeliveryExecutive? selected;
    if (rows.isNotEmpty) {
      selected = rows.firstWhere((row) => row.cashCollected.minor > 0,
          orElse: () => rows.first);
      for (final row in rows) {
        if (row.id == _selectedId) selected = row;
      }
    }
    return CardBox(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('الطيارين', style: T.h3.copyWith(color: p.t1)),
              const Spacer(),
              Num('${rows.length}',
                  style: T.label.copyWith(color: p.t3, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            flex: 3,
            child: rows.isEmpty
                ? const EmptyState(
                    message: 'لا طيارين مسجلين.', icon: Icons.person_outline)
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        for (final row in rows)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: _courierRow(p, row,
                                selected: row.id == selected?.id),
                          ),
                      ],
                    ),
                  ),
          ),
          const Divider(height: 18, color: Colors.transparent),
          if (selected != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(R.card),
                border: Border.all(color: p.w06),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('تسوية نقدية ${selected.name}',
                      style: T.label.copyWith(
                          color: p.t1, fontSize: 12.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  _settleRow(p, 'رحلات اليوم', '${selected.deliveriesToday}'),
                  const SizedBox(height: 4),
                  _settleRow(p, 'المطلوب تسليمه', _cash(selected.cashCollected),
                      strong: true),
                  const SizedBox(height: 10),
                  Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.centerRight,
                    decoration: BoxDecoration(
                      color: p.bg,
                      borderRadius: BorderRadius.circular(R.chip),
                      border: Border.all(color: p.w06),
                    ),
                    child: Text('المبلغ المستلم فعليًا',
                        style: T.tiny.copyWith(color: p.t5, fontSize: 11)),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.w06,
                      borderRadius: BorderRadius.circular(R.chip),
                    ),
                    child: Text('اعتماد التسوية',
                        style: T.label.copyWith(
                            color: p.t4, fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 12),
                  SectionLabel('تسويات اليوم'),
                  const SizedBox(height: 6),
                  Text('لا تسويات اليوم.',
                      style: T.tiny.copyWith(color: p.t5, fontSize: 11)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _cash(Money money) {
    final value = money.minor / 100;
    return '${value.toStringAsFixed(2)} ج.م';
  }

  Widget _settleRow(Palette p, String label, String value, {bool strong = false}) {
    return Row(
      children: [
        Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
        const Spacer(),
        Num(value,
            style: (strong ? T.money : T.label).copyWith(
                color: p.t1, fontSize: strong ? 15 : 12)),
      ],
    );
  }

  Widget _courierRow(Palette p, DeliveryExecutive row, {required bool selected}) {
    return GestureDetector(
      onTap: () => setState(() => _selectedId = row.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? Palette.accent.withValues(alpha: 0.07) : p.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: selected ? Palette.accent.withValues(alpha: 0.45) : p.w06),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.w06,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(row.name.characters.first,
                  style: T.label.copyWith(color: p.t2, fontSize: 12)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.label.copyWith(
                          color: p.t1, fontSize: 12, fontWeight: FontWeight.w600)),
                  Text('${row.deliveriesToday} رحلات اليوم',
                      style: T.tiny.copyWith(color: p.t4, fontSize: 10)),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusPill(
                  label: row.statusLabel,
                  tone: row.isAvailable
                      ? PillTone.good
                      : row.isOnDelivery
                          ? PillTone.info
                          : PillTone.neutral,
                  fontSize: 9.5,
                ),
                if (row.cashCollected.minor > 0) ...[
                  const SizedBox(height: 3),
                  Num(_cash(row.cashCollected),
                      style: T.tiny.copyWith(color: p.t3, fontSize: 10)),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
