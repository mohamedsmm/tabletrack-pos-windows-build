import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../orders/domain/models.dart';
import '../data/refund_repository.dart';
import '../domain/models.dart';

class RefundListView extends StatelessWidget {
  const RefundListView({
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
                  Text('مرتجع', style: T.h1.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text('اختر الطلب ثم الأصناف المرتجعة',
                      style: T.small.copyWith(color: p.t4)),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: 280,
                child: SearchBox(hint: 'رقم الطلب أو اسم العميل…', height: 44),
              ),
              const SizedBox(width: 8),
              SoftButton(label: 'تحديث', icon: Icons.refresh, height: 44, onTap: onRefresh),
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
                : orders.isEmpty
                    ? const EmptyState(message: 'لا توجد طلبات قابلة للاسترجاع.')
                    : GridView.builder(
                        padding: EdgeInsets.zero,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 2.7,
                        ),
                        itemCount: orders.length,
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          return CardBox(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Text(order.displayNumber,
                                        style: T.label.copyWith(color: p.t1)),
                                    const Spacer(),
                                    Text(
                                      '${order.orderTypeName ?? 'صالة'}${order.tableName != null ? ' · طاولة ${order.tableName}' : ''}',
                                      style: T.tiny.copyWith(color: p.t4),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(order.customerName ?? 'بدون اسم',
                                    style: T.small.copyWith(color: p.t2)),
                                const Spacer(),
                                Row(
                                  children: [
                                    MoneyText(order.total,
                                        style: T.money.copyWith(fontSize: 15), symbol: true),
                                    const Spacer(),
                                    StatusPill(
                                      label: order.isPaid ? 'مدفوع' : 'غير مدفوع',
                                      tone: order.isPaid ? PillTone.good : PillTone.neutral,
                                      fontSize: 10.5,
                                    ),
                                  ],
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

class RefundPanel extends StatefulWidget {
  const RefundPanel({super.key, required this.reasons, this.order});

  final PosOrder? order;
  final List<RefundReason> reasons;

  @override
  State<RefundPanel> createState() => _RefundPanelState();
}

class _RefundPanelState extends State<RefundPanel> {
  final Map<int, int> _quantities = {};
  int? _reasonId;
  String _method = 'cash';

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final order = widget.order;
    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: order == null
          ? const EmptyState(message: 'اختر طلبًا.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text('مرتجع من طلب ${order.displayNumber}',
                        style: T.h3.copyWith(color: p.t1, fontSize: 17)),
                    const Spacer(),
                    SoftButton(label: 'إرجاع الطلب كاملًا', height: 34, fontSize: 12, onTap: () {}),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    children: [
                      for (final line in order.items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(line.name,
                                        style: T.small.copyWith(color: p.t1)),
                                    Text('${line.quantity} × ${line.price.format()} ج.م',
                                        style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                                  ],
                                ),
                              ),
                              _Stepper(
                                value: _quantities[line.id] ?? 0,
                                max: line.quantity,
                                onChanged: (value) =>
                                    setState(() => _quantities[line.id] = value),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      SectionLabel('سبب المرتجع'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final reason in widget.reasons)
                            SoftButton(
                              label: reason.reason,
                              height: 34,
                              fontSize: 12,
                              active: _reasonId == reason.id,
                              onTap: () => setState(() => _reasonId = reason.id),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SectionLabel('طريقة الإرجاع'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: SoftButton(
                              label: 'نقدًا من الدرج',
                              height: 40,
                              fontSize: 12.5,
                              active: _method == 'cash',
                              onTap: () => setState(() => _method = 'cash'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SoftButton(
                              label: 'نفس طريقة الدفع',
                              height: 40,
                              fontSize: 12.5,
                              active: _method == 'original',
                              onTap: () => setState(() => _method = 'original'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                CardBox(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text('إجمالي المرتجع', style: T.label.copyWith(color: p.t1)),
                          const Spacer(),
                          MoneyText(
                            Money(order.items
                                .where((line) => (_quantities[line.id] ?? 0) > 0)
                                .fold<int>(
                                    0,
                                    (sum, line) =>
                                        sum + line.price.minor * (_quantities[line.id] ?? 0))),
                            style: T.moneyBig.copyWith(fontSize: 20),
                            symbol: true,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                PrimaryButton(
                  label: 'طلب موافقة المدير',
                  height: 52,
                  expand: true,
                  enabled: _reasonId != null && _quantities.values.any((q) => q > 0),
                  onTap: () {},
                ),
                const SizedBox(height: 6),
                Text(
                  'يُسجّل المرتجع باسم الكاشير والمدير ويظهر في تقرير الوردية.',
                  textAlign: TextAlign.center,
                  style: T.tiny.copyWith(color: p.t5, fontSize: 11),
                ),
              ],
            ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, required this.max, required this.onChanged});

  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      children: [
        _StepButton(icon: Icons.add, onTap: () => onChanged((value + 1).clamp(0, max))),
        SizedBox(
          width: 30,
          child: Center(
            child: Num('$value', style: T.label.copyWith(color: p.t1)),
          ),
        ),
        _StepButton(icon: Icons.remove, onTap: () => onChanged((value - 1).clamp(0, max))),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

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
