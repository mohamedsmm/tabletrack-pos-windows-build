import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';

// Methods the dashboard's payment window offers, in its order; online gateways are left to the website.
const _methodLabels = <String, (String, IconData)>{
  'cash': ('نقدًا', Icons.payments_outlined),
  'card': ('بطاقة', Icons.credit_card),
  'upi': ('إنستاباي', Icons.qr_code_2),
  'bank_transfer': ('تحويل بنكي', Icons.account_balance_outlined),
  'due': ('آجل', Icons.schedule),
};

/// The payment window from the merchant's design, laid over the sale: method
/// tabs on one side and the quick amounts plus keypad on the other. It returns
/// the amount and method confirmed, method `split` to split the bill, or null
/// when the cashier backs out. Nothing is paid here: the caller sends it.
class PayScreen extends StatefulWidget {
  const PayScreen({
    super.key,
    required this.total,
    required this.due,
    this.paid = Money.zero,
    this.orderNumber,
    this.typeLabel,
    this.methods = const ['cash', 'card'],
    this.allowSplit = true,
  });

  final Money total;
  final Money due;
  final Money paid;
  final String? orderNumber;
  final String? typeLabel;
  final List<String> methods;
  final bool allowSplit;

  @override
  State<PayScreen> createState() => _PayScreenState();
}

class _PayScreenState extends State<PayScreen> {
  String _method = 'cash';
  String _tendered = '';

  Money get _typed {
    if (_tendered.isEmpty) return Money.zero;
    final parts = _tendered.split('.');
    final whole = int.tryParse(parts[0].isEmpty ? '0' : parts[0]) ?? 0;
    final fraction = parts.length > 1 ? parts[1].padRight(2, '0').substring(0, 2) : '00';
    return Money(whole * 100 + (int.tryParse(fraction) ?? 0));
  }

  Money get _received => _tendered.isEmpty ? widget.due : _typed;

  Money get _change {
    final change = _received.minor - widget.due.minor;
    return Money(change < 0 ? 0 : change);
  }

  void _press(String key) {
    setState(() {
      if (key == 'back') {
        if (_tendered.isNotEmpty) {
          _tendered = _tendered.substring(0, _tendered.length - 1);
        }
        return;
      }
      if (key == 'clear') {
        _tendered = '';
        return;
      }
      _method = 'cash';
      final next = '$_tendered$key';
      // Keep the entry a plain number: no leading zeros, at most two decimals.
      if (next.length > 9) return;
      final dot = _tendered.indexOf('.');
      if (dot >= 0 && (key == '.' || _tendered.length - dot > 2)) return;
      _tendered = next.startsWith('0') && next.length > 1 && !next.startsWith('0.')
          ? next.substring(1)
          : next;
    });
  }

  List<Money> get _quick {
    final due = widget.due.minor;
    final out = <int>[due];
    for (final step in <int>[5000, 10000, 20000, 50000, 100000]) {
      final rounded = ((due + step - 1) ~/ step) * step;
      if (!out.contains(rounded) && rounded > due) out.add(rounded);
    }
    return [for (final minor in out.take(4)) Money(minor)];
  }

  List<String> get _tabs => [
        for (final key in _methodLabels.keys)
          if (widget.methods.contains(key)) key,
        if (widget.allowSplit) 'split',
      ];

  void _confirm() {
    final amount = _method == 'cash' ? _received : widget.due;
    if (amount.minor <= 0) return;
    Navigator.of(context).pop((amount: amount, method: _method));
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final change = _change;
    final hasChange = _method == 'cash' && _tendered.isNotEmpty && change.minor > 0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: ColoredBox(
          color: p.scrim,
          child: Center(
        child: Container(
          width: 800,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.raised,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: p.w08),
            boxShadow: [BoxShadow(color: p.shadow, blurRadius: 80, offset: const Offset(0, 40))],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _left(p, change, hasChange)),
              const SizedBox(width: 14),
              SizedBox(width: 320, child: _right(p)),
            ],
          ),
        ),
          ),
        ),
      ),
    );
  }

  Widget _left(Palette p, Money change, bool hasChange) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الدفع',
                        style: T.h2.copyWith(color: p.t1, fontSize: 22, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (widget.orderNumber != null) 'طلب #${widget.orderNumber}',
                        if (widget.typeLabel != null) widget.typeLabel!,
                      ].join(' · '),
                      style: T.small.copyWith(color: p.t4, fontSize: 13),
                    ),
                  ],
                ),
              ),
              _CloseButton(onTap: () => Navigator.of(context).pop()),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(color: p.w04, borderRadius: BorderRadius.circular(20)),
            child: GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.6,
              children: [
                for (final id in _tabs)
                  id == 'split'
                      ? _methodTab(p, id, 'تقسيم', Icons.call_split)
                      : _methodTab(p, id, _methodLabels[id]!.$1, _methodLabels[id]!.$2),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('المطلوب', style: T.small.copyWith(color: p.t4, fontSize: 13.5)),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(widget.due.format(),
                        style: T.money.copyWith(
                            color: p.t1,
                            fontSize: 44,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1)),
                    const SizedBox(width: 6),
                    Text('ج.م', style: T.small.copyWith(color: p.t4, fontSize: 15)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (_method == 'cash')
            Row(
              children: [
                Expanded(
                  child: _box(
                    p,
                    label: 'المبلغ المستلم',
                    value: _received.format(),
                    background: p.w04,
                    border: p.w06,
                    labelColor: p.t4,
                    valueColor: p.t1,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _box(
                    p,
                    label: hasChange ? 'الباقي' : 'المتبقي',
                    value: change.format(),
                    background: hasChange ? p.good.withAlpha(36) : p.w04,
                    border: Colors.transparent,
                    labelColor: hasChange ? p.good : p.t4,
                    valueColor: hasChange ? p.good : p.t2,
                  ),
                ),
              ],
            ),
          if (_method != 'cash' && _method != 'split')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                switch (_method) {
                  'card' => 'أدخل المبلغ على ماكينة البطاقات، وبعد نجاح العملية اضغط «تأكيد الدفع».',
                  'due' => 'يُسجَّل المبلغ دَينًا على الطلب، ويُحصَّل لاحقًا من الطلبات.',
                  _ => 'تأكد من وصول التحويل بالمبلغ كاملًا، ثم اضغط «تأكيد الدفع».',
                },
                style: T.small.copyWith(color: p.t4, fontSize: 14.5, height: 1.8),
              ),
            ),
          if (_method == 'split')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'قسّم الحساب بالتساوي على أكثر من شخص، ويدفع كل واحد بطريقته.',
                style: T.small.copyWith(color: p.t4, fontSize: 14.5, height: 1.8),
              ),
            ),
          const Spacer(),
          _ConfirmButton(
            label: _method == 'split' ? 'تقسيم الحساب' : 'تأكيد الدفع وطباعة الإيصال',
            enabled: (_method == 'cash' ? _received : widget.due).minor > 0,
            onTap: _confirm,
          ),
        ],
      ),
    );
  }

  Widget _methodTab(Palette p, String id, String label, IconData icon) {
    final active = _method == id;
    return Tappable(
        onTap: () => setState(() => _method = id),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: active ? p.inv : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 19, color: active ? p.invText : p.t4),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.label.copyWith(
                          color: active ? p.invText : p.t4,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ),
        ),
    );
  }

  Widget _box(
    Palette p, {
    required String label,
    required String value,
    required Color background,
    required Color border,
    required Color labelColor,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: T.small.copyWith(color: labelColor, fontSize: 12.5)),
          const SizedBox(height: 4),
          Text(value,
              style: T.money.copyWith(
                  color: valueColor, fontSize: 24, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _right(Palette p) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: p.sunken, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.9,
            children: [
              for (final amount in _quick)
                _QuickAmount(
                  label: amount.minor == widget.due.minor ? 'المبلغ بالضبط' : amount.format(),
                  onTap: () => setState(() {
                    _method = 'cash';
                    _tendered = amount.toApi();
                  }),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _Keypad(onPress: _press),
        ],
      ),
    );
  }
}

class _QuickAmount extends StatelessWidget {
  const _QuickAmount({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tappable(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.w08),
          ),
          child: Text(label,
              style: T.label.copyWith(color: p.t2, fontSize: 14.5, fontWeight: FontWeight.w500)),
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onPress});

  final void Function(String key) onPress;

  static const _keys = <(String, String)>[
    ('1', '1'),
    ('2', '2'),
    ('3', '3'),
    ('4', '4'),
    ('5', '5'),
    ('6', '6'),
    ('7', '7'),
    ('8', '8'),
    ('9', '9'),
    ('00', '00'),
    ('0', '0'),
    ('⌫', 'back'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Column(
      children: [
        for (var row = 0; row < 4; row++)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                for (var col = 0; col < 3; col++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: col == 2 ? 0 : 8),
                      child: Tappable(
                        onTap: () => onPress(_keys[row * 3 + col].$2),
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: Container(
                            height: 62,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: p.w06,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              _keys[row * 3 + col].$1,
                              style: T.h2.copyWith(
                                  color: p.t1, fontSize: 22, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({required this.label, required this.enabled, required this.onTap});

  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tappable(
      onTap: enabled ? onTap : null,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: enabled ? Palette.accent : p.w06,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.print_outlined,
                  size: 20, color: enabled ? Palette.onAccent : p.t4),
              const SizedBox(width: 10),
              Text(label,
                  style: T.label.copyWith(
                      color: enabled ? Palette.onAccent : p.t4,
                      fontSize: 17,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tappable(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.w10),
          ),
          child: Icon(Icons.close, size: 20, color: p.t4),
        ),
      ),
    );
  }
}

// SUMMARY
// The payment sheet: picks the payment method, takes the cash received on a keypad (whole pounds and
// up to two decimals), suggests round amounts and shows the change before the order is paid.
