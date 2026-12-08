import 'package:flutter/material.dart';

import '../../../core/arabic_date.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/models.dart';

class ShiftView extends StatefulWidget {
  const ShiftView({
    super.key,
    required this.movements,
    required this.onRefresh,
    this.denominations = const [],
    this.session,
    this.loading = false,
    this.error,
    this.openOrders = 0,
    this.onShowOrders,
    this.onClose,
    this.onOpen,
  });

  final CashSession? session;
  final List<CashMovement> movements;

  /// The drawer's own denominations, as the server lists them. The count is
  /// sent back by id, so nothing here is invented on the device.
  final List<Denomination> denominations;
  final VoidCallback onRefresh;
  final bool loading;
  final String? error;
  final int openOrders;
  final VoidCallback? onShowOrders;
  final void Function(Money countedCash, Map<int, int> counts)? onClose;
  final Future<void> Function(Money openingFloat)? onOpen;

  @override
  State<ShiftView> createState() => _ShiftViewState();
}

class _ShiftViewState extends State<ShiftView> {
  /// Counts keyed by denomination id.
  final Map<int, int> _counts = {};
  String? _reason;
  bool _opening = false;
  // Empty on purpose: a pre-filled zero is how a real opening float gets
  // skipped. The hint shows the format, the cashier types the amount.
  final TextEditingController _float = TextEditingController();

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  /// Largest denomination first, the way a cashier counts a drawer.
  List<Denomination> get _sortedDenominations {
    final list = [...widget.denominations];
    list.sort((a, b) => b.value.minor.compareTo(a.value.minor));
    return list;
  }

  Money get _counted {
    var minor = 0;
    for (final denomination in widget.denominations) {
      minor += denomination.value.minor * (_counts[denomination.id] ?? 0);
    }
    return Money(minor);
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final session = widget.session;
    if (session == null && !widget.loading && widget.error == null) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: _openForm(context, p),
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _main(context, p, session)),
        const SizedBox(width: 12),
        SizedBox(width: 392, child: _drawer(context, p, session)),
      ],
    );
  }

  Widget _main(BuildContext context, Palette p, CashSession? session) {
    if (widget.loading) {
      return const CardBox(
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (widget.error != null) {
      return CardBox(
        child: EmptyState(message: widget.error!, icon: Icons.wifi_off),
      );
    }
    if (session == null) {
      return const CardBox(
        child: EmptyState(
          message: 'لا وردية مفتوحة.',
          icon: Icons.savings_outlined,
        ),
      );
    }
    final duration = session.openedAt == null
        ? ''
        : _duration(DateTime.now().difference(session.openedAt!));
    final average = session.ordersCount == 0
        ? Money.zero
        : Money(session.salesTotal.minor ~/ session.ordersCount);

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
                  Text('الوردية الحالية', style: T.h2.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text(
                    'الوردية #${session.id}'
                    '${session.openedAt != null ? ' · بدأت ${ArabicDate.clock(session.openedAt!)}' : ''}'
                    '${session.openedByName != null ? ' مع ${session.openedByName}' : ''}'
                    '${duration.isNotEmpty ? ' · المدة $duration' : ''}'
                    '${session.deviceName != null ? ' · جهاز ${session.deviceName}' : ''}',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                  ),
                ],
              ),
              const Spacer(),
              SoftButton(label: 'حركة نقدية', height: 34, onTap: () {}),
              const SizedBox(width: 6),
              SoftButton(
                label: 'تحديث',
                icon: Icons.refresh,
                height: 34,
                onTap: widget.onRefresh,
              ),
            ],
          ),
          if (widget.openOrders > 0) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFFF0A32C).withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(R.card),
                border: Border.all(
                  color: const Color(0xFFF0A32C).withValues(alpha: 0.28),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    'يوجد ${widget.openOrders} طلبات مفتوحة · يُفضّل إغلاقها أو تحويلها للوردية التالية قبل الجرد.',
                    style: T.label.copyWith(color: p.t1, fontSize: 12),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: widget.onShowOrders,
                    child: Row(
                      children: [
                        Text(
                          'عرض الطلبات',
                          style: T.tiny.copyWith(color: p.t3, fontSize: 11.5),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.arrow_back, size: 13, color: p.t3),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _kpi(
                  p,
                  'مبيعات الوردية',
                  session.salesTotal,
                  strong: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: _kpi(p, 'عدد الطلبات', session.ordersCount)),
              const SizedBox(width: 8),
              Expanded(child: _kpi(p, 'متوسط الطلب', average)),
              const SizedBox(width: 8),
              Expanded(
                child: _kpi(p, 'المرتجعات', session.refunds, negative: true),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _moneyCard(
                  p,
                  'النقدية في الدرج',
                  [
                    ('رصيد البداية', session.openingBalance, false),
                    ('مبيعات نقدية', session.cashSales, false),
                    ('مرتجعات نقدية', session.refunds, true),
                    ('إيداعات', session.cashIn, false),
                    ('مسحوبات', session.cashOut, true),
                  ],
                  'المتبقي في الدرج',
                  session.expectedCash,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _moneyCard(
                  p,
                  'مبيعات خارج الدرج',
                  [
                    ('بطاقات', session.cardSales, false),
                    ('إستنابي', session.walletSales, false),
                    ('منصات التوصيل', session.deliveryAppSales, false),
                    ('آجل على العملاء', session.creditSales, false),
                  ],
                  'الإجمالي',
                  session.outOfDrawerSales,
                  note: 'تُطابق مع تقرير جهاز البطاقات ومنصات التوصيل، ولا تدخل في جرد الدرج.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(child: _movements(context, p)),
        ],
      ),
    );
  }

  /// No shift yet: the screen asks for the opening float and opens one. It is
  /// not a closing panel with a disabled close button.
  Widget _openForm(BuildContext context, Palette p) {
    final float = Money.tryParse(_float.text) ?? Money.zero;
    return CardBox(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('فتح وردية', style: T.h2.copyWith(color: p.t1)),
          const SizedBox(height: 3),
          Text(
            'أدخل العهدة الافتتاحية النقدية الموجودة في الدرج، ثم ابدأ البيع.',
            style: T.small.copyWith(color: p.t4),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: 320,
            child: PosField(
              label: 'العهدة الافتتاحية',
              controller: _float,
              hint: '0.00',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              suffix: Text('ج.م', style: T.small.copyWith(color: p.t4)),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              PrimaryButton(
                label: _opening
                    ? 'جارٍ فتح الوردية…'
                    : 'فتح الوردية وبدء البيع',
                height: 46,
                fontSize: 14,
                color: Palette.accent,
                foreground: const Color(0xFF0A0A0B),
                onTap: _opening
                    ? null
                    : () async {
                        setState(() => _opening = true);
                        try {
                          await widget.onOpen?.call(float);
                        } finally {
                          if (mounted) setState(() => _opening = false);
                        }
                      },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'يُسجَّل مع الفتح اسم الموظف والجهاز ووقت البدء تلقائيًا.',
            style: T.tiny.copyWith(color: p.t4),
          ),
        ],
      ),
    );
  }

  String _duration(Duration value) {
    final hours = value.inHours;
    final minutes = value.inMinutes.remainder(60);
    if (hours == 0) return '$minutes د';
    return '$hours س $minutes د';
  }

  Widget _kpi(
    Palette p,
    String label,
    Object value, {
    bool strong = false,
    bool negative = false,
  }) {
    final money = value is Money ? value : null;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(color: p.w06),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
          const SizedBox(height: 4),
          if (money != null)
            MoneyText(
              money,
              style: (strong ? T.moneyBig : T.money).copyWith(
                fontSize: strong ? 18 : 15,
                color: negative && money.minor != 0
                    ? const Color(0xFFC7401F)
                    : p.t1,
              ),
              symbol: true,
            )
          else
            Num(
              '${value is int ? value : 0}',
              style: T.money.copyWith(fontSize: 15, color: p.t1),
            ),
        ],
      ),
    );
  }

  Widget _moneyCard(
    Palette p,
    String title,
    List<(String, Money, bool)> rows,
    String totalLabel,
    Money total, {
    String? note,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(color: p.w06),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            textAlign: TextAlign.end,
            style: T.label.copyWith(
              color: p.t1,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: [
                  Text(
                    row.$1,
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                  ),
                  const Spacer(),
                  Num(
                    '${row.$3 && row.$2.minor != 0 ? '-' : ''}${row.$2.format()}',
                    style: T.tiny.copyWith(
                      color: row.$3 && row.$2.minor != 0
                          ? const Color(0xFFC7401F)
                          : p.t2,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Divider(color: p.w06, height: 1),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                totalLabel,
                style: T.label.copyWith(
                  color: p.t1,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              MoneyText(
                total,
                style: T.money.copyWith(fontSize: 17),
                symbol: true,
              ),
            ],
          ),
          if (note != null) ...[
            const SizedBox(height: 6),
            Text(note, style: T.tiny.copyWith(color: p.t5, fontSize: 9.5)),
          ],
        ],
      ),
    );
  }

  Widget _movements(BuildContext context, Palette p) {
    final rows = widget.movements;
    return Container(
      decoration: BoxDecoration(
        color: p.bg,
        borderRadius: BorderRadius.circular(R.panel),
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'حركات الدرج',
                style: T.label.copyWith(
                  color: p.t1,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                'كل حركة تُسجّل باسم الموظف وتُرفع مع الوردية',
                style: T.tiny.copyWith(color: p.t5, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (rows.isEmpty)
            Expanded(
              child: Center(
                child: Text(
                  'لا حركات نقدية في هذه الوردية.',
                  style: T.tiny.copyWith(color: p.t5, fontSize: 11.5),
                ),
              ),
            )
          else
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (final row in rows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: p.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: p.w06),
                          ),
                          child: Row(
                            children: [
                              if (row.at != null)
                                Num(
                                  ArabicDate.clock(row.at!),
                                  style: T.tiny.copyWith(
                                    color: p.t4,
                                    fontSize: 10.5,
                                  ),
                                ),
                              const SizedBox(width: 8),
                              StatusPill(
                                label: row.kindLabel,
                                tone:
                                    row.kind.toLowerCase().contains('out') ||
                                        row.kind.toLowerCase() == 'safe_drop'
                                    ? PillTone.warn
                                    : PillTone.good,
                                fontSize: 9.5,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  row.reasonLabel == row.kindLabel
                                      ? ''
                                      : row.reasonLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: T.tiny.copyWith(
                                    color: p.t2,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                row.userName,
                                style: T.tiny.copyWith(
                                  color: p.t4,
                                  fontSize: 10.5,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Num(
                                '${row.kind.toLowerCase().contains('out') || row.kind.toLowerCase() == 'safe_drop' ? '-' : '+'}${row.amount.format()}',
                                style: T.label.copyWith(
                                  color:
                                      row.kind.toLowerCase().contains('out') ||
                                          row.kind.toLowerCase() == 'safe_drop'
                                      ? const Color(0xFFC7401F)
                                      : const Color(0xFF1F7A50),
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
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

  Widget _drawer(BuildContext context, Palette p, CashSession? session) {
    final expected = session?.expectedCash ?? Money.zero;
    final counted = _counted;
    final difference = counted - expected;
    final countedEntered = counted.minor > 0;
    final hasDifference = difference.minor != 0;
    // Closing needs a count, and a difference needs a reason before it can act.
    final canClose = countedEntered && (!hasDifference || _reason != null);

    return CardBox(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'جرد الدرج',
            textAlign: TextAlign.end,
            style: T.h3.copyWith(color: p.t1),
          ),
          const SizedBox(height: 2),
          Text(
            'عدّ الفكة والورق، والإجمالي يُحسب تلقائيًا.',
            textAlign: TextAlign.end,
            style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
          ),
          const SizedBox(height: 10),
          // Everything that grows scrolls inside the panel, so the header and
          // the close button always stay where they belong.
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final denomination in _sortedDenominations)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: _denomination(p, denomination),
                    ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.card,
                      borderRadius: BorderRadius.circular(R.card),
                      border: Border.all(color: p.w06),
                    ),
                    child: Column(
                      children: [
                        _drawerRow(p, 'المتوقع', expected),
                        const SizedBox(height: 6),
                        _drawerRow(p, 'المعدود', counted, strong: true),
                        const SizedBox(height: 8),
                        // The difference is only a fact once someone counts.
                        // Until then it reads "—" in a neutral tone.
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: countedEntered && hasDifference
                                ? (difference.minor < 0
                                          ? const Color(0xFFC7401F)
                                          : const Color(0xFF1F7A50))
                                      .withValues(alpha: 0.10)
                                : p.card,
                            border: Border.all(
                              color: countedEntered && hasDifference
                                  ? (difference.minor < 0
                                            ? const Color(0xFFC7401F)
                                            : const Color(0xFF1F7A50))
                                        .withValues(alpha: 0.35)
                                  : p.w06,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Text(
                                countedEntered && hasDifference
                                    ? (difference.minor < 0 ? 'عجز' : 'زيادة')
                                    : 'الفرق',
                                style: T.label.copyWith(
                                  color: countedEntered && hasDifference
                                      ? (difference.minor < 0
                                            ? const Color(0xFFC7401F)
                                            : const Color(0xFF1F7A50))
                                      : p.t4,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              if (countedEntered && hasDifference)
                                Num(
                                  difference.format(),
                                  style: T.money.copyWith(
                                    fontSize: 14,
                                    color: difference.minor < 0
                                        ? const Color(0xFFC7401F)
                                        : const Color(0xFF1F7A50),
                                  ),
                                )
                              else
                                Text(
                                  '—',
                                  style: T.money.copyWith(
                                    fontSize: 14,
                                    color: p.t4,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (countedEntered && hasDifference)
                    SectionLabel('سبب الفرق (مطلوب)'),
                  if (countedEntered && hasDifference)
                    const SizedBox(height: 6),
                  if (countedEntered && hasDifference)
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      alignment: WrapAlignment.end,
                      children: [
                        for (final reason in const [
                          'خطأ في الباقي',
                          'فكة ناقصة',
                          'سبب آخر',
                        ])
                          _chip(
                            p,
                            reason,
                            _reason == reason,
                            () => setState(() => _reason = reason),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          _TouchTarget(
            height: 52,
            radius: R.chip,
            enabled: canClose,
            color: Palette.accent,
            onTap: canClose
                ? () => _confirmClose(context, expected, counted, difference)
                : null,
            child: Text(
              !countedEntered
                  ? 'أدخل العدّ أولًا'
                  : (hasDifference && _reason == null
                        ? 'اختر سبب الفرق'
                        : 'إغلاق الوردية وطباعة التقرير'),
              style: T.label.copyWith(
                color: canClose ? const Color(0xFF0A0A0B) : p.t4,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerRow(
    Palette p,
    String label,
    Money value, {
    bool strong = false,
  }) {
    return Row(
      children: [
        Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
        const Spacer(),
        MoneyText(
          value,
          style: (strong ? T.money : T.tiny).copyWith(
            fontSize: strong ? 18 : 12,
            color: p.t1,
          ),
          symbol: true,
        ),
      ],
    );
  }

  Widget _chip(Palette p, String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: active ? p.w06 : p.card,
          borderRadius: BorderRadius.circular(R.chip),
          border: Border.all(color: active ? p.w14 : p.w06),
        ),
        child: Text(
          label,
          style: T.tiny.copyWith(
            color: active ? p.t1 : p.t3,
            fontSize: 11,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _denomination(Palette p, Denomination denomination) {
    final value = denomination.value.minor;
    final count = _counts[denomination.id] ?? 0;
    final total = denomination.value * count;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.w06),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 76,
            child: Row(
              children: [
                Num(
                  Money(value).format(),
                  style: T.label.copyWith(color: p.t1, fontSize: 12),
                ),
                const SizedBox(width: 3),
                Text('ج.م', style: T.tiny.copyWith(color: p.t4, fontSize: 9.5)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _step(
                  p,
                  Icons.add,
                  () => setState(() => _counts[denomination.id] = count + 1),
                ),
                SizedBox(
                  width: 38,
                  child: Center(
                    child: Num(
                      '$count',
                      style: T.label.copyWith(color: p.t1, fontSize: 12.5),
                    ),
                  ),
                ),
                _step(
                  p,
                  Icons.remove,
                  () => setState(
                    () => _counts[denomination.id] = (count - 1).clamp(0, 999),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 74,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Num(
                total.format(),
                style: T.tiny.copyWith(
                  color: count == 0 ? p.t4 : p.t1,
                  fontSize: 11.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _step(Palette p, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: p.bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: p.w06),
        ),
        child: Icon(icon, size: 14, color: p.t2),
      ),
    );
  }

  /// Closing is destructive: name the shift and the money before it happens.
  Future<void> _confirmClose(
    BuildContext context,
    Money expected,
    Money counted,
    Money difference,
  ) async {
    final p = Palette.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: p.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(R.panel),
        ),
        title: Text('إغلاق الوردية؟', style: T.h3.copyWith(color: p.t1)),
        content: Text(
          'سيتم إغلاق الوردية الحالية وطباعة تقرير الإغلاق.\n'
          'المتوقع ${expected.format()} ج.م، المعدود ${counted.format()} ج.م، '
          'الفرق ${difference.format()} ج.م.',
          style: T.small.copyWith(color: p.t3, height: 1.6),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        actions: [
          _TouchTarget(
            width: 110,
            height: 48,
            radius: R.field,
            onTap: () => Navigator.of(context).pop(false),
            child: Text(
              'إلغاء',
              style: T.small.copyWith(color: p.t2, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 8),
          _TouchTarget(
            width: 170,
            height: 48,
            radius: R.field,
            color: Palette.accent,
            onTap: () => Navigator.of(context).pop(true),
            child: Text(
              'إغلاق الوردية',
              style: T.small.copyWith(
                color: const Color(0xFF0A0A0B),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.onClose?.call(counted, Map<int, int>.from(_counts));
    }
  }
}

/// A tap target that is never smaller than 48dp, shows a pressed state, and
/// looks disabled instead of merely dimmed.
class _TouchTarget extends StatefulWidget {
  const _TouchTarget({
    required this.child,
    this.onTap,
    this.enabled = true,
    this.width,
    this.height = 48,
    this.radius = 12,
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool enabled;
  final double? width;
  final double height;
  final double radius;
  final Color? color;

  @override
  State<_TouchTarget> createState() => _TouchTargetState();
}

class _TouchTargetState extends State<_TouchTarget> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final active = widget.enabled && widget.onTap != null;
    return GestureDetector(
      onTapDown: active ? (_) => setState(() => _down = true) : null,
      onTapUp: active ? (_) => setState(() => _down = false) : null,
      onTapCancel: active ? () => setState(() => _down = false) : null,
      onTap: active ? widget.onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        width: widget.width,
        height: widget.height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: !active ? p.w05 : (_down ? p.w14 : (widget.color ?? p.w06)),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
        child: widget.child,
      ),
    );
  }
}
