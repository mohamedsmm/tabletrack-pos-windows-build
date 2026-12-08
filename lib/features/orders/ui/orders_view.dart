import 'package:flutter/material.dart';

import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../kitchen/domain/models.dart';
import '../domain/filter.dart';
import '../data/orders_repository.dart';
import '../domain/models.dart';

/// The orders board: the list with its filters and pending confirmations on the
/// leading side, the selected order's detail on the trailing side.
class OrdersView extends StatelessWidget {
  const OrdersView({
    super.key,
    required this.orders,
    this.total = 0,
    this.counters = OrderCounters.empty,
    required this.filter,
    required this.onStatus,
    required this.onSearch,
    required this.onRefresh,
    this.loading = false,
    this.error,
    this.now,
    this.selected,
    this.kots = const [],
    this.detailLoading = false,
    this.onSelect,
    this.onAccept,
    this.onReject,
    this.onMarkReady,
    this.onPrint,
    this.onCancel,
    this.onAddItems,
    this.onRefund,
  });

  /// The server's count for the current filter, not the page size.
  final int total;

  /// Real per-bucket counts from `/pos/orders/counters`.
  final OrderCounters counters;

  final List<PosOrder> orders;
  final OrdersFilter filter;
  final ValueChanged<String> onStatus;
  final ValueChanged<String> onSearch;
  final VoidCallback onRefresh;
  final bool loading;
  final String? error;
  final DateTime? now;
  final PosOrder? selected;
  final List<Kot> kots;
  final bool detailLoading;
  final ValueChanged<PosOrder>? onSelect;
  final ValueChanged<PosOrder>? onAccept;
  final ValueChanged<PosOrder>? onReject;
  final ValueChanged<PosOrder>? onMarkReady;

  /// Sends the printed check for the open order.
  final ValueChanged<PosOrder>? onPrint;

  /// Cancels through the cancel route; shown only while the server allows it.
  final ValueChanged<PosOrder>? onCancel;
  final ValueChanged<PosOrder>? onAddItems;
  final ValueChanged<PosOrder>? onRefund;

  /// Each chip names the server values it accepts. The list route sends the
  /// service axis in `status` (placed, confirmed, food_ready, ...), and the
  /// money axis only on a single order, so a money chip matches when present.
  static const _statusChips = <(String, String)>[
    ('', 'الكل'),
    ('placed', 'جديدة'),
    ('preparing', 'قيد التحضير'),
    ('food_ready,ready_for_pickup', 'جاهزة'),
    ('out_for_delivery', 'مع الطيار'),
    ('billed,payment_due', 'غير مدفوعة'),
    ('completed,delivered,served', 'مكتملة'),
  ];

  static const _typeChips = <(String, String)>[
    ('all', 'الكل'),
    ('refund', 'مرتجع'),
    ('dine_in', 'صالة'),
    ('takeaway', 'استلام'),
    ('delivery', 'توصيل'),
  ];

  DateTime get _now => now ?? DateTime.now();

  List<PosOrder> get _visible {
    final search = filter.search.trim();
    return orders.where((order) {
      if (filter.status != null && filter.status!.isNotEmpty) {
        if (!_matches(order, filter.status!)) return false;
      }
      if (search.isEmpty) return true;
      final haystack = [
        order.displayNumber,
        order.customerName ?? '',
        order.customerPhone ?? '',
        order.tableName ?? '',
      ].join(' ');
      return haystack.toLowerCase().contains(search.toLowerCase());
    }).toList();
  }

  /// True when the order belongs to the chip's key. A key may list several
  /// server values separated by commas, and type chips match the order type.
  bool _matches(PosOrder order, String key) {
    if (key.isEmpty || key == 'all') return true;
    if (key == 'refund') return order.moneyStatus == 'refunded';
    if (key == 'dine_in' || key == 'delivery' || key == 'takeaway') {
      final slug = (order.orderTypeSlug ?? '').toLowerCase();
      if (key == 'dine_in') return slug.contains('dine');
      if (key == 'delivery') return slug.contains('delivery');
      return slug.contains('pickup') ||
          slug.contains('take') ||
          slug.contains('away');
    }
    final values = key.split(',');
    return values.contains(order.status) ||
        values.contains(order.serviceStatus) ||
        values.contains(order.moneyStatus);
  }

  /// The chip's number, or null when the server does not break that bucket
  /// down. Showing the page size here was worse than showing nothing.
  String? _count(String status) {
    final value = counters.forStatus(status);
    if (value != null) return '$value';
    if (status.isEmpty) return total > 0 ? '$total' : null;
    return null;
  }

  PosOrder? get _pending {
    // `status` carries the server's display string ("Order Confirmed"), so the
    // axis slugs are what decide. A brand-new online order sits on `placed`.
    for (final order in orders) {
      final placed = order.status == 'placed' ||
          order.serviceStatus == 'placed' ||
          order.orderStatus == 'placed';
      if (order.isOnline && placed) return order;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final visible = _visible;
    final pending = _pending;

    return Row(
      children: [
        SizedBox(width: 404, child: _detail(context, p)),
        const SizedBox(width: 12),
        Expanded(
          child: Panel(
            padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('الطلبات', style: T.h1.copyWith(color: p.t1)),
                        Text('اليوم · ${total > 0 ? total : orders.length} طلب',
                            style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
                      ],
                    ),
                    const Spacer(),
                    SizedBox(
                      width: 240,
                      child: SearchBox(
                        hint: 'رقم الطلب، اسم العميل أو الهاتف…',
                        onChanged: onSearch,
                        height: 44,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SoftButton(
                      label: 'تحديث',
                      icon: Icons.refresh,
                      height: 44,
                      onTap: onRefresh,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _chips(
                  p,
                  _typeChips
                      .map((chip) {
                        final count = counters.forType(chip.$1);
                        return (
                          count == null ? chip.$2 : '${chip.$2} · $count طلب',
                          filter.status == chip.$1,
                          () => onStatus(chip.$1),
                        );
                      })
                      .toList(),
                ),
                const SizedBox(height: 8),
                _chips(
                  p,
                  _statusChips
                      .map((chip) => (
                            '${chip.$2}${_count(chip.$1) == null ? '' : '  ${_count(chip.$1)}'}',
                            (filter.status ?? '') == chip.$1,
                            () => onStatus(chip.$1),
                          ))
                      .toList(),
                ),
                if (pending != null) ...[
                  const SizedBox(height: 10),
                  _pendingBanner(context, p, pending),
                ],
                const SizedBox(height: 12),
                Expanded(child: _grid(context, p, visible)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _chips(Palette p, List<(String, bool, VoidCallback)> chips) {
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final chip in chips)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: GestureDetector(
                onTap: chip.$3,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: chip.$2 ? const Color(0xFF121214) : p.panel,
                    borderRadius: BorderRadius.circular(R.pill),
                    border: Border.all(
                        color: chip.$2 ? const Color(0xFF121214) : p.w08),
                  ),
                  child: Text(
                    chip.$1,
                    style: T.label.copyWith(
                      fontSize: 12.5,
                      color: chip.$2 ? Colors.white : p.t2,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _pendingBanner(BuildContext context, Palette p, PosOrder order) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(R.tile),
        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'طلب أونلاين جديد #${order.displayNumber} بانتظار التأكيد',
                  style: T.label.copyWith(color: p.t1, fontSize: 13.5),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    order.orderTypeLabel,
                    order.customerName ?? 'عميل',
                    '${order.itemsCount} أصناف',
                    Money(order.total.minor).format(),
                    'ج.م',
                    'الدفع عند الاستلام',
                  ].join(' · '),
                  style: T.tiny.copyWith(color: p.t4, fontSize: 11.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          PrimaryButton(
            label: 'قبول وإرسال للمطبخ',
            height: 42,
            onTap: () => onAccept?.call(order),
          ),
          const SizedBox(width: 6),
          SoftButton(
            label: 'رفض',
            height: 42,
            onTap: () => onReject?.call(order),
          ),
        ],
      ),
    );
  }

  Widget _grid(BuildContext context, Palette p, List<PosOrder> visible) {
    if (loading && orders.isEmpty) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
    }
    if (error != null && orders.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyState(message: error!, icon: Icons.wifi_off),
          const SizedBox(height: 10),
          SoftButton(label: 'إعادة المحاولة', onTap: onRefresh),
        ],
      );
    }
    if (visible.isEmpty) {
      return const EmptyState(
        message: 'لا طلبات في هذا التصنيف.',
        icon: Icons.receipt_long_outlined,
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 6),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 420,
        mainAxisExtent: 138,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: visible.length,
      itemBuilder: (context, index) {
        final order = visible[index];
        return _OrderCard(
          order: order,
          now: _now,
          selected: selected?.id == order.id,
          onTap: () => onSelect?.call(order),
        );
      },
    );
  }

  Widget _detail(BuildContext context, Palette p) {
    final order = selected;
    if (order == null) {
      return Panel(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('تفاصيل الطلب', style: T.h1.copyWith(color: p.t1)),
            const Spacer(),
            const EmptyState(
              message: 'اختر طلبًا لعرض تفاصيله وتذاكر مطبخه.',
              icon: Icons.touch_app_outlined,
            ),
            const Spacer(),
          ],
        ),
      );
    }

    final steps = _timeline(order);
    final ready = order.status == 'ready';

    return Panel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('#${order.displayNumber}',
                  style: T.h1.copyWith(color: p.t1, fontSize: 24)),
              const Spacer(),
              StatusPill(label: order.statusLabel, tone: _tone(order), dot: true),
            ],
          ),
          const SizedBox(height: 2),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              [
                order.orderTypeLabel,
                order.source == 'online' ? 'أونلاين' : 'كاشير',
                if (order.createdAt != null) _clock(order.createdAt!),
              ].join(' · '),
              style: T.tiny.copyWith(color: p.t4, fontSize: 11.5),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetaTile(
                  label: 'الطاولة',
                  value: order.tableName ?? '—',
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _MetaTile(label: 'الأفراد', value: '${order.pax ?? 1}'),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _MetaTile(label: 'الكاشير', value: order.cashierName ?? '—'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CardBox(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
            child: Column(
              children: [
                for (var i = 0; i < steps.length; i++)
                  _TimelineRow(
                    label: steps[i].$1,
                    time: steps[i].$2,
                    done: steps[i].$3,
                    current: steps[i].$4,
                    last: i == steps.length - 1,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: (order.status == 'kot' || ready) ? 'الطلب جاهز' : 'تم التقديم',
            height: 48,
            expand: true,
            onTap: () => onMarkReady?.call(order),
          ),
          const SizedBox(height: 12),
          SectionLabel('تذاكر المطبخ'),
          const SizedBox(height: 6),
          Expanded(
            child: kots.isEmpty
                ? Align(
                    alignment: AlignmentDirectional.topStart,
                    child: Text('لا تذاكر بعد.',
                        style: T.tiny.copyWith(color: p.t5, fontSize: 11.5)),
                  )
                : ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: kots.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) => _KotCard(kot: kots[index]),
                  ),
          ),
          const SizedBox(height: 10),
          _AccountCard(order: order),
          const SizedBox(height: 10),
          Row(
            children: [
              if (onAddItems != null && !order.isClosed) ...[
                Expanded(
                  child: SoftButton(
                    label: 'إضافة أصناف',
                    icon: Icons.add_shopping_cart_outlined,
                    height: 44,
                    onTap: () => onAddItems!(order),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              if (onRefund != null && order.amountPaid > Money.zero) ...[
                Expanded(
                  child: SoftButton(
                    label: 'مرتجع',
                    icon: Icons.undo,
                    height: 44,
                    onTap: () => onRefund!(order),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: SoftButton(
                  label: 'طباعة',
                  icon: Icons.print_outlined,
                  height: 44,
                  onTap: onPrint == null ? null : () => onPrint!(order),
                ),
              ),
              if (onCancel != null && order.canMoney('canceled')) ...[
                const SizedBox(width: 6),
                Expanded(
                  child: SoftButton(
                    label: 'إلغاء',
                    icon: Icons.cancel_outlined,
                    height: 44,
                    onTap: () => onCancel!(order),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  List<(String, String?, bool, bool)> _timeline(PosOrder order) {
    final status = order.status;
    final created = order.createdAt;
    final confirmed = status != 'placed' && status != 'draft';
    final preparing = status == 'kot' || status == 'billed' || status == 'paid' || status == 'ready';
    final ready = status == 'ready' || status == 'billed' || status == 'paid';
    final served = status == 'billed' || status == 'paid';
    final done = status == 'paid';
    // TableTrack only sends when the order was placed, so later steps show no time.
    return [
      ('جديد', created == null ? null : _clock(created), true, status == 'placed' || status == 'draft'),
      ('مؤكد', null, confirmed, false),
      ('قيد التحضير', null, preparing, status == 'kot'),
      ('جاهز', null, ready, status == 'ready'),
      ('تم التقديم', null, served, false),
      ('مكتمل', null, done, false),
    ];
  }

  String _clock(DateTime value) =>
      '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

  PillTone _tone(PosOrder order) {
    switch (order.status) {
      case 'placed':
      case 'draft':
        return PillTone.info;
      case 'kot':
        return PillTone.accent;
      case 'ready':
        return PillTone.good;
      case 'billed':
        return PillTone.warn;
      case 'paid':
        return PillTone.neutral;
      case 'canceled':
      case 'cancelled':
        return PillTone.bad;
      default:
        return PillTone.neutral;
    }
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.now,
    required this.selected,
    required this.onTap,
  });

  final PosOrder order;
  final DateTime now;
  final bool selected;
  final VoidCallback onTap;

  static const _stepLabels = ['جديد', 'مؤكد', 'تحضير', 'جاهز'];

  int get _step {
    switch (order.status) {
      case 'placed':
      case 'draft':
        return 0;
      case 'kot':
        return 2;
      case 'ready':
        return 3;
      case 'billed':
      case 'paid':
        return 4;
      default:
        return 1;
    }
  }

  String get _ago {
    final created = order.createdAt;
    if (created == null) return '';
    final minutes = now.difference(created).inMinutes;
    if (minutes < 60) return 'منذ $minutes د';
    return 'منذ ${now.difference(created).inHours} س';
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final summary = order.items
        .map((line) => '${line.name} ${line.quantity}×')
        .take(3)
        .join('، ');
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(R.card),
          border: Border.all(
            color: selected ? Palette.accent : p.w06,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: tileTint(context, order.displayNumber),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _typeIcon(order.orderTypeSlug, order.orderTypeName),
                    size: 16,
                    color: Palette.accent,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '#${order.displayNumber} · ${order.customerName ?? order.tableName ?? 'عميل'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: T.label.copyWith(color: p.t1, fontSize: 13),
                      ),
                      Text(
                        [
                          order.orderTypeLabel,
                          if (order.tableName != null) 'طاولة ${order.tableName}',
                          if (_ago.isNotEmpty) _ago,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              summary.isEmpty ? '${order.itemsCount} أصناف' : summary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.tiny.copyWith(color: p.t3, fontSize: 11.5),
            ),
            const SizedBox(height: 8),
            Row(
              textDirection: TextDirection.ltr,
              children: [
                for (var i = 0; i < 4; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 3),
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: i < _step ? Palette.accent : p.w10,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const Spacer(),
            Row(
              children: [
                StatusPill(
                  label: order.statusLabel,
                  tone: PillTone.accent,
                  fontSize: 10.5,
                ),
                const SizedBox(width: 4),
                StatusPill(
                  label: order.isPaid ? 'مدفوع' : 'حساب مفتوح',
                  tone: order.isPaid ? PillTone.good : PillTone.neutral,
                  fontSize: 10.5,
                ),
                const Spacer(),
                MoneyText(order.total,
                    style: T.money.copyWith(fontSize: 14), symbol: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

IconData _typeIcon(String? slug, String? name) {
  final key = '${slug ?? ''} ${name ?? ''}'.toLowerCase();
  if (key.contains('deliver')) return Icons.delivery_dining;
  if (key.contains('pickup') ||
      key.contains('takeaway') ||
      key.contains('take_away')) {
    return Icons.shopping_bag_outlined;
  }
  if (key.contains('return') || key.contains('refund')) {
    return Icons.assignment_return_outlined;
  }
  return Icons.restaurant;
}

class _MetaTile extends StatelessWidget {
  const _MetaTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.w06),
      ),
      child: Column(
        children: [
          Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
          const SizedBox(height: 2),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.label.copyWith(color: p.t1, fontSize: 12.5)),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.label,
    required this.time,
    required this.done,
    required this.current,
    required this.last,
  });

  final String label;
  final String? time;
  final bool done;
  final bool current;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final active = done || current;
    return Row(
      children: [
        Column(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? Palette.accent : p.panel,
                border: Border.all(
                  color: active ? Palette.accent : p.w14,
                  width: 1.5,
                ),
              ),
              child: current
                  ? const Center(
                      child: SizedBox(
                        width: 5,
                        height: 5,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    )
                  : null,
            ),
            if (!last)
              Container(width: 1.5, height: 18, color: active ? Palette.accent : p.w10),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(bottom: last ? 0 : 18),
            child: Row(
              children: [
                Text(
                  label,
                  style: T.small.copyWith(
                    fontSize: 12.5,
                    color: current ? p.t1 : (done ? p.t2 : p.t5),
                    fontWeight: current ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                const Spacer(),
                if (time != null)
                  Num(time!, style: T.tiny.copyWith(color: p.t5, fontSize: 10.5)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _KotCard extends StatelessWidget {
  const _KotCard({required this.kot});

  final Kot kot;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return CardBox(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (kot.placeName != null) ...[
                Text(kot.placeName!,
                    style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
                const SizedBox(width: 6),
              ],
              Text('تذكرة #${kot.number}',
                  style: T.label.copyWith(color: p.t1, fontSize: 12.5)),
              const Spacer(),
              StatusPill(
                label: kot.statusLabel,
                tone: kot.isReady ? PillTone.good : PillTone.accent,
                fontSize: 10.5,
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final item in kot.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Text(item.statusLabel,
                      style: T.tiny.copyWith(
                        fontSize: 10.5,
                        color: item.isDone ? p.good : p.t4,
                      )),
                  const Spacer(),
                  Text('${item.quantity}× ${item.name}',
                      style: T.tiny.copyWith(color: p.t2, fontSize: 11.5)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.order});

  final PosOrder order;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('الحساب', style: T.label.copyWith(color: p.t1, fontSize: 12.5)),
              const Spacer(),
              StatusPill(
                label: order.isPaid ? 'مدفوع' : 'حساب مفتوح',
                tone: order.isPaid ? PillTone.good : PillTone.neutral,
                fontSize: 10.5,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              MoneyText(order.total, style: T.small.copyWith(fontSize: 12)),
              const Spacer(),
              Text('المجموع + الضريبة والخدمة',
                  style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
            ],
          ),
          const Divider(height: 16),
          Row(
            children: [
              MoneyText(order.balance,
                  style: T.moneyBig.copyWith(fontSize: 20), symbol: true),
              const Spacer(),
              Text('المتبقي', style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}
