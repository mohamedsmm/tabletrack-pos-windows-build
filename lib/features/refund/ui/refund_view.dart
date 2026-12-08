import 'package:flutter/material.dart';

import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../orders/domain/models.dart';
import '../domain/models.dart';

class RefundRequest {
  const RefundRequest({
    required this.quantities,
    required this.reasonId,
    required this.method,
    required this.total,
  });

  final Map<int, int> quantities;
  final int reasonId;
  final String method;
  final Money total;
}

class RefundPanel extends StatefulWidget {
  const RefundPanel({
    super.key,
    required this.order,
    required this.items,
    required this.reasons,
    required this.onSubmit,
    required this.onClose,
    this.busy = false,
    this.error,
  });

  final PosOrder order;
  final List<ReturnableItem> items;
  final List<RefundReason> reasons;
  final ValueChanged<RefundRequest> onSubmit;
  final VoidCallback onClose;
  final bool busy;
  final String? error;

  @override
  State<RefundPanel> createState() => _RefundPanelState();
}

class _RefundPanelState extends State<RefundPanel> {
  final Map<int, int> _quantities = {};
  int? _reasonId;
  String _method = 'cash';

  Money get _total {
    var minor = 0;
    for (final item in widget.items) {
      minor += item.unitRefund.minor * (_quantities[item.orderItemId] ?? 0);
    }
    return Money(minor);
  }

  bool get _ready => _reasonId != null && _total > Money.zero && !widget.busy;

  void _returnAll() => setState(() {
        for (final item in widget.items) {
          _quantities[item.orderItemId] = item.returnable;
        }
      });

  Widget _chip(Palette p, String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: active ? p.w06 : p.card,
            borderRadius: BorderRadius.circular(R.chip),
            border: Border.all(color: active ? p.w14 : p.w06),
          ),
          child: Text(label,
              style: T.tiny.copyWith(
                  color: active ? p.t1 : p.t3,
                  fontSize: 11.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final returnable = widget.items.where((item) => item.returnable > 0).toList();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('مرتجع من طلب ${widget.order.displayNumber}',
                  style: T.h3.copyWith(color: p.t1, fontSize: 17)),
              const Spacer(),
              if (returnable.isNotEmpty)
                SoftButton(label: 'إرجاع الطلب كاملًا', height: 34, fontSize: 12, onTap: _returnAll),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: returnable.isEmpty
                ? const EmptyState(message: 'لا توجد أصناف متبقية للإرجاع في هذا الطلب.')
                : ListView(
                    children: [
                      for (final item in returnable)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.name, style: T.small.copyWith(color: p.t1)),
                                    Text(
                                      'متاح ${item.returnable} من ${item.quantity} · ${item.unitRefund.format()} ج.م للوحدة',
                                      style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                              _Stepper(
                                value: _quantities[item.orderItemId] ?? 0,
                                max: item.returnable,
                                onChanged: (value) =>
                                    setState(() => _quantities[item.orderItemId] = value),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      SectionLabel('سبب المرتجع'),
                      const SizedBox(height: 8),
                      if (widget.reasons.isEmpty)
                        Text('لا توجد أسباب مرتجع. أضفها من لوحة التحكم أولًا.',
                            style: T.small.copyWith(color: p.bad))
                      else
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final reason in widget.reasons)
                              _chip(p, reason.reason, _reasonId == reason.id,
                                  () => setState(() => _reasonId = reason.id)),
                          ],
                        ),
                      const SizedBox(height: 14),
                      SectionLabel('طريقة الإرجاع'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _chip(p, 'نقدًا من الدرج', _method == 'cash',
                              () => setState(() => _method = 'cash')),
                          const SizedBox(width: 8),
                          _chip(p, 'نفس طريقة الدفع', _method == 'original',
                              () => setState(() => _method = 'original')),
                        ],
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 8),
          CardBox(
            child: Row(
              children: [
                Text('إجمالي المرتجع', style: T.label.copyWith(color: p.t1)),
                const Spacer(),
                MoneyText(_total, style: T.moneyBig.copyWith(fontSize: 20), symbol: true),
              ],
            ),
          ),
          if (widget.error != null) ...[
            const SizedBox(height: 8),
            Text(widget.error!, textAlign: TextAlign.center, style: T.small.copyWith(color: p.bad)),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: SoftButton(label: 'رجوع', height: 52, onTap: widget.onClose)),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  label: widget.busy ? 'جارٍ التسجيل…' : 'تسجيل المرتجع',
                  height: 52,
                  onTap: _ready
                      ? () => widget.onSubmit(RefundRequest(
                            quantities: Map.of(_quantities),
                            reasonId: _reasonId!,
                            method: _method,
                            total: _total,
                          ))
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'يُسجّل المرتجع باسم الكاشير، وإذا احتاج موافقة يُطلب الرقم السري للمدير، ويظهر في تقرير الوردية.',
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
