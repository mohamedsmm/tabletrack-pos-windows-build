import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/arabic_date.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../data/shift_repository.dart';
import '../domain/models.dart';

class ShiftView extends StatelessWidget {
  const ShiftView({
    super.key,
    required this.movements,
    required this.onRefresh,
    this.session,
    this.loading = false,
    this.error,
  });

  final CashSession? session;
  final List<CashMovement> movements;
  final VoidCallback onRefresh;
  final bool loading;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final current = session;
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
                  Text('الوردية الحالية', style: T.h1.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text(
                    current == null
                        ? 'لا توجد وردية مفتوحة'
                        : 'وردة ${current.id} · بدأت ${current.openedAt == null ? '' : ArabicDate.clockMeridiem(current.openedAt!)} · ${current.openedByName ?? ''}',
                    style: T.small.copyWith(color: p.t4),
                  ),
                ],
              ),
              const Spacer(),
              SoftButton(label: 'حركة نقدية', height: 40, onTap: () {}),
              const SizedBox(width: 6),
              SoftButton(label: 'تحديث', icon: Icons.refresh, height: 40, onTap: onRefresh),
            ],
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(error!, style: T.small.copyWith(color: p.bad)),
            ),
          const SizedBox(height: 12),
          if (loading && current == null)
            const Center(child: CircularProgressIndicator())
          else if (current == null)
            const Expanded(
              child: EmptyState(
                message: 'افتح وردية من شاشة القفل للبدء.',
                icon: Icons.point_of_sale_outlined,
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'مبيعات الوردية',
                    value: current.cashSales.format(),
                    suffix: 'ج.م',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    label: 'عدد الطلبات',
                    value: '${current.ordersCount}',
                    suffix: 'طلب',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    label: 'متوسط الطلب',
                    value: current.ordersCount == 0
                        ? '0.00'
                        : Money(current.cashSales.minor ~/ current.ordersCount).format(),
                    suffix: 'ج.م',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    label: 'المرتجعات',
                    value: current.refunds.format(),
                    suffix: 'ج.م',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionLabel('النقدية في الدرج'),
                        const SizedBox(height: 10),
                        _MoneyRow(label: 'رصيد البداية', value: current.openingBalance),
                        _MoneyRow(label: 'مبيعات نقدية', value: current.cashSales),
                        _MoneyRow(
                          label: 'مرتجعات نقدية',
                          value: -current.refunds,
                          color: p.bad,
                        ),
                        _MoneyRow(label: 'إيداعات', value: current.cashIn),
                        _MoneyRow(
                          label: 'مسحوبات',
                          value: -current.cashOut,
                          color: p.bad,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Divider(height: 1),
                        ),
                        Row(
                          children: [
                            Text('المتوقع في الدرج',
                                style: T.label.copyWith(color: p.t1)),
                            const Spacer(),
                            MoneyText(current.expectedCash,
                                style: T.moneyBig.copyWith(fontSize: 22), symbol: true),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionLabel('مبيعات خارج الدرج'),
                        const SizedBox(height: 10),
                        _MoneyRow(label: 'بطاقات', value: current.cardSales),
                        _MoneyRow(label: 'إنستاباي', value: current.walletSales),
                        _MoneyRow(label: 'منصات التوصيل', value: current.deliveryAppSales),
                        _MoneyRow(label: 'آجل على العملاء', value: current.creditSales),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Divider(height: 1),
                        ),
                        Row(
                          children: [
                            Text('الإجمالي', style: T.label.copyWith(color: p.t1)),
                            const Spacer(),
                            MoneyText(current.outOfDrawerSales,
                                style: T.moneyBig.copyWith(fontSize: 22), symbol: true),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: CardBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionLabel('حركات الدرج'),
                    const SizedBox(height: 8),
                    Expanded(
                      child: movements.isEmpty
                          ? const EmptyState(message: 'لا حركات على الدرج بعد.')
                          : ListView.separated(
                              itemCount: movements.length,
                              separatorBuilder: (context, index) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final movement = movements[index];
                                final negative = movement.kind.contains('out') ||
                                    movement.kind.contains('drop');
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  child: Row(
                                    children: [
                                      if (movement.at != null)
                                        Num(ArabicDate.clock(movement.at!),
                                            style: T.tiny.copyWith(color: p.t4)),
                                      const SizedBox(width: 10),
                                      StatusPill(
                                        label: movement.kindLabel,
                                        tone: negative ? PillTone.warn : PillTone.good,
                                        fontSize: 11,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(movement.reason,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: T.small.copyWith(color: p.t2)),
                                      ),
                                      Text(movement.userName,
                                          style: T.tiny.copyWith(color: p.t4)),
                                      const SizedBox(width: 10),
                                      MoneyText(
                                        negative ? -movement.amount : movement.amount,
                                        style: T.small.copyWith(color: p.t2),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({required this.label, required this.value, this.color});

  final String label;
  final Money value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label, style: T.small.copyWith(color: p.t4, fontSize: 12.5)),
          const Spacer(),
          MoneyText(value,
              style: T.small.copyWith(color: color ?? p.t2, fontSize: 12.5)),
        ],
      ),
    );
  }
}

class CountDrawerPanel extends StatelessWidget {
  const CountDrawerPanel({
    super.key,
    required this.denominations,
    required this.counts,
    required this.counted,
    required this.expected,
    required this.onCount,
    this.onClose,
  });

  final List<Denomination> denominations;
  final Map<int, int> counts;
  final Money counted;
  final Money expected;
  final void Function(int value, int count) onCount;
  final Future<void> Function()? onClose;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final values = denominations.isEmpty
        ? const [20000, 10000, 5000, 2000, 1000, 500, 100, 50]
        : denominations.map((d) => d.value.minor).toList();
    final difference = counted - expected;
    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('جرد الدرج', style: T.h1.copyWith(color: p.t1)),
          const SizedBox(height: 2),
          Text('عدّ الفلوس فئة فئة، والإجمالي يُحسب تلقائيًا.',
              style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.separated(
              itemCount: values.length,
              separatorBuilder: (context, index) => const SizedBox(height: 6),
              itemBuilder: (context, index) {
                final value = values[index];
                final count = counts[value] ?? 0;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: p.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.w06),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 62,
                        child: MoneyText(Money(value),
                            style: T.small.copyWith(color: p.t2)),
                      ),
                      const Spacer(),
                      _CountButton(
                        icon: Icons.add,
                        onTap: () => onCount(value, count + 1),
                      ),
                      SizedBox(
                        width: 34,
                        child: Center(
                          child: Num('$count',
                              style: T.label.copyWith(color: p.t1, fontSize: 13)),
                        ),
                      ),
                      _CountButton(
                        icon: Icons.remove,
                        onTap: () => onCount(value, count > 0 ? count - 1 : 0),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 76,
                        child: MoneyText(Money(value * count),
                            style: T.small.copyWith(color: p.t4, fontSize: 12)),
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
              children: [
                Row(
                  children: [
                    Text('المتوقع', style: T.small.copyWith(color: p.t4)),
                    const Spacer(),
                    MoneyText(expected, style: T.money.copyWith(fontSize: 15)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text('المعدود', style: T.label.copyWith(color: p.t1)),
                    const Spacer(),
                    MoneyText(counted,
                        style: T.moneyBig.copyWith(fontSize: 18), symbol: true),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: (difference.isZero ? p.good : p.bad).withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Text(difference.isZero ? 'مطابق' : 'عجز',
                          style: T.small.copyWith(
                            color: difference.isZero ? p.good : p.bad,
                          )),
                      const Spacer(),
                      MoneyText(difference,
                          style: T.small.copyWith(
                            color: difference.isZero ? p.good : p.bad,
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: 'إغلاق الوردية وطباعة التقرير',
            height: 52,
            expand: true,
            enabled: onClose != null,
            onTap: () => onClose?.call(),
          ),
        ],
      ),
    );
  }
}

class _CountButton extends StatelessWidget {
  const _CountButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: p.w05,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 14, color: p.t2),
      ),
    );
  }
}
