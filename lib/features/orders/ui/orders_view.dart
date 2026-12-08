import 'package:flutter/material.dart';

import '../domain/filter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/arabic_date.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/models.dart';

class OrdersView extends StatelessWidget {
  const OrdersView({
    super.key,
    required this.orders,
    required this.filter,
    required this.onStatus,
    required this.onSearch,
    required this.onRefresh,
    this.loading = false,
    this.error,
    this.now,
  });

  final List<PosOrder> orders;
  final OrdersFilter filter;
  final ValueChanged<String?> onStatus;
  final ValueChanged<String> onSearch;
  final VoidCallback onRefresh;
  final bool loading;
  final String? error;
  final DateTime? now;

  static const _statusFilters = [
    ('', 'الكل'),
    ('placed', 'جديدة'),
    ('confirmed', 'قيد التحضير'),
    ('kot', 'قيد التحضير'),
    ('billed', 'بانتظار الدفع'),
    ('paid', 'مكتملة'),
    ('canceled', 'ملغي'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final date = now ?? DateTime.now();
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
                  Text('الطلبات', style: T.h1.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text(
                    'اليوم · ${orders.length} طلب',
                    style: T.small.copyWith(color: p.t4),
                  ),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: 320,
                child: SearchBox(
                  hint: 'رقم الطلب، اسم العميل أو الهاتف…',
                  height: 44,
                  onChanged: onSearch,
                ),
              ),
              const SizedBox(width: 8),
              SoftButton(label: 'تحديث', icon: Icons.refresh, height: 44, onTap: onRefresh),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final entry in _statusFilters)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: SoftButton(
                      label: entry.$2,
                      height: 38,
                      fontSize: 13,
                      active: (filter.status ?? '') == entry.$1,
                      onTap: () => onStatus(entry.$1.isEmpty ? null : entry.$1),
                    ),
                  ),
              ],
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(error!, style: T.small.copyWith(color: p.bad)),
            ),
          const SizedBox(height: 12),
          Expanded(
            child: loading && orders.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : orders.isEmpty
                    ? const EmptyState(message: 'لا توجد طلبات في هذا النطاق.')
                    : GridView.builder(
                        padding: EdgeInsets.zero,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 2.55,
                        ),
                        itemCount: orders.length,
                        itemBuilder: (context, index) =>
                            _OrderCard(order: orders[index], now: date),
                      ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.now});

  final PosOrder order;
  final DateTime now;

  Color _tone(Palette p) => switch (order.status) {
        'paid' => p.good,
        'canceled' => p.bad,
        'billed' => Palette.accent,
        _ => p.t3,
      };

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return CardBox(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(order.displayNumber,
                  style: T.h3.copyWith(color: p.t1, fontSize: 16)),
              const SizedBox(width: 6),
              if (order.customerName != null)
                Flexible(
                  child: Text('· ${order.customerName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.small.copyWith(color: p.t4, fontSize: 12.5)),
                ),
              const Spacer(),
              StatusPill(
                label: order.statusLabel,
                tone: order.status == 'paid'
                    ? PillTone.good
                    : order.status == 'canceled'
                        ? PillTone.bad
                        : order.status == 'billed'
                            ? PillTone.accent
                            : PillTone.neutral,
                dot: true,
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            [
              order.orderTypeName ?? 'صالة',
              if (order.tableName != null) 'طاولة ${order.tableName}',
              if (order.createdAt != null) ArabicDate.since(order.createdAt!, now: now),
            ].join(' · '),
            style: T.tiny.copyWith(color: p.t4, fontSize: 11.5),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < 6; i++)
                Expanded(
                  child: Container(
                    height: 4,
                    margin: const EdgeInsets.only(left: 3),
                    decoration: BoxDecoration(
                      color: i < 4 ? _tone(p) : p.w08,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Text('${order.itemsCount} صنف',
                  style: T.tiny.copyWith(color: p.t4)),
              const Spacer(),
              MoneyText(order.total,
                  style: T.money.copyWith(fontSize: 16), symbol: true),
            ],
          ),
        ],
      ),
    );
  }
}

class OrderDetailPanel extends StatelessWidget {
  const OrderDetailPanel({super.key, this.order});

  final PosOrder? order;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final current = order;
    return Panel(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: current == null
          ? const EmptyState(message: 'اختر طلبًا لعرض تفاصيله.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(current.displayNumber,
                        style: T.h1.copyWith(color: p.t1)),
                    const Spacer(),
                    StatusPill(label: current.statusLabel, tone: PillTone.accent, dot: true),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${current.orderTypeName ?? 'صالة'} · ${current.customerName ?? 'بدون اسم'}',
                  style: T.small.copyWith(color: p.t4),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MiniTile(
                        label: 'الطاولة',
                        value: current.tableName ?? '—',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniTile(
                        label: 'الأصناف',
                        value: '${current.itemsCount}',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniTile(
                        label: 'الوقت',
                        value: current.createdAt == null
                            ? '—'
                            : ArabicDate.clock(current.createdAt!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: CardBox(
                    child: current.items.isEmpty
                        ? const EmptyState(message: 'لا توجد أصناف معروضة.')
                        : ListView.separated(
                            itemCount: current.items.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final line = current.items[index];
                              return Row(
                                children: [
                                  Text('${line.quantity}×',
                                      style: T.tiny.copyWith(color: p.t4)),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(line.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: T.small.copyWith(color: p.t2)),
                                  ),
                                  MoneyText(line.total,
                                      style: T.small.copyWith(color: p.t3)),
                                ],
                              );
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                CardBox(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text('المجموع', style: T.small.copyWith(color: p.t4)),
                          const Spacer(),
                          MoneyText(current.total, style: T.money.copyWith(fontSize: 15)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text('المدفوع', style: T.small.copyWith(color: p.t4)),
                          const Spacer(),
                          MoneyText(current.amountPaid, style: T.money.copyWith(fontSize: 15)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text('المتبقي', style: T.label.copyWith(color: p.t1)),
                          const Spacer(),
                          MoneyText(current.balance,
                              style: T.moneyBig.copyWith(fontSize: 20), symbol: true),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: SoftButton(
                        label: 'طباعة',
                        height: 44,
                        icon: Icons.print_outlined,
                        onTap: () {},
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SoftButton(
                        label: 'إلى المطبخ',
                        height: 44,
                        onTap: () {},
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _MiniTile extends StatelessWidget {
  const _MiniTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.w06),
      ),
      child: Column(
        children: [
          Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
          const SizedBox(height: 2),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.label.copyWith(color: p.t1, fontSize: 13)),
        ],
      ),
    );
  }
}
