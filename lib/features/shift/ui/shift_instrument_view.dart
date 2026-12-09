import 'package:flutter/material.dart';

import '../../../core/arabic_date.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/models.dart';
import 'shift_view.dart';

/// Figures in both directions are set in one mono face so a column of money
/// lines up digit for digit.
const String kMono = 'Mono';

/// Red for a shortfall, the one place a saturated second colour is allowed.
const Color kShort = Color(0xFFC7401F);
const Color kOver = Color(0xFF1F7A50);

/// The state a shift screen keeps while the cashier counts the drawer: the
/// count per denomination id, the reason for a difference, and the busy flag.
/// Both directions share it, so both count, validate and close the same way.
mixin ShiftDraft<T extends StatefulWidget> on State<T> {
  List<Denomination> get denominations;

  /// Counts keyed by the server's denomination id.
  final Map<int, int> counts = <int, int>{};
  String? reason;
  bool opening = false;

  /// Largest denomination first, the way a cashier counts a drawer.
  List<Denomination> get sortedDenominations {
    final list = [...denominations];
    list.sort((a, b) => b.value.minor.compareTo(a.value.minor));
    return list;
  }

  int countOf(int id) => counts[id] ?? 0;

  void step(int id, int delta) {
    setState(() => counts[id] = (countOf(id) + delta).clamp(0, 999));
  }

  void chooseReason(String value) => setState(() => reason = value);

  Money get counted {
    var minor = 0;
    for (final denomination in denominations) {
      minor += denomination.value.minor * countOf(denomination.id);
    }
    return Money(minor);
  }

  bool get countedEntered => counted.minor > 0;
}

/// A tap target that never drops below 48dp, shows a pressed state, and looks
/// disabled instead of merely dimmed.
class DirectionTap extends StatefulWidget {
  const DirectionTap({
    super.key,
    required this.child,
    this.onTap,
    this.width,
    this.height = 48,
    this.radius = R.field,
    this.color,
    this.border,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double? width;
  final double height;
  final double radius;
  final Color? color;
  final Color? border;

  @override
  State<DirectionTap> createState() => _DirectionTapState();
}

class _DirectionTapState extends State<DirectionTap> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final enabled = widget.onTap != null;
    final base = widget.color ?? p.card;
    final fill = !enabled
        ? p.w04
        : (_down ? Color.alphaBlend(p.w14, base) : base);
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapCancel: enabled ? () => setState(() => _down = false) : null,
      onTapUp: enabled ? (_) => setState(() => _down = false) : null,
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        width: widget.width,
        height: widget.height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(color: widget.border ?? p.w06),
        ),
        child: widget.child,
      ),
    );
  }
}

/// The counting list, skinned for whichever direction is showing. Rows are one
/// denomination each, stepper first so a thumb lands on it without aiming.
class DirectionDenominationRow extends StatelessWidget {
  const DirectionDenominationRow({
    super.key,
    required this.denomination,
    required this.count,
    required this.onStep,
    this.paper = false,
  });

  final Denomination denomination;
  final int count;
  final void Function(int delta) onStep;
  final bool paper;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final total = denomination.value * count;
    final value = Text(
      denomination.value.format(),
      style: TextStyle(
        fontFamily: kMono,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: p.t1,
      ),
      textDirection: TextDirection.ltr,
    );
    final stepper = Row(
      mainAxisSize: MainAxisSize.min,
      // Fixed left-to-right order so minus and plus never swap sides.
      textDirection: TextDirection.ltr,
      children: [
        DirectionTap(
          width: 48,
          height: 44,
          radius: 12,
          onTap: count > 0 ? () => onStep(-1) : null,
          child: Icon(Icons.remove, size: 17, color: count > 0 ? p.t2 : p.t4),
        ),
        SizedBox(
          width: 34,
          child: Center(
            child: Text(
              '$count',
              style: TextStyle(
                fontFamily: kMono,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: count > 0 ? p.t1 : p.t4,
              ),
            ),
          ),
        ),
        DirectionTap(
          width: 48,
          height: 44,
          radius: 12,
          onTap: () => onStep(1),
          child: Icon(Icons.add, size: 17, color: p.t2),
        ),
      ],
    );

    if (paper) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            SizedBox(width: 58, child: value),
            Text(
              '×',
              style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.t4),
            ),
            const SizedBox(width: 4),
            stepper,
            const Spacer(),
            Text(
              total.format(),
              style: TextStyle(
                fontFamily: kMono,
                fontSize: 13,
                color: count > 0 ? p.t1 : p.t4,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: count > 0
            ? Color.alphaBlend(Palette.accent.withValues(alpha: 0.06), p.card)
            : p.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: count > 0 ? Palette.accent.withValues(alpha: 0.35) : p.w06,
        ),
      ),
      child: Row(
        children: [
          value,
          const SizedBox(width: 10),
          stepper,
          const Spacer(),
          Text(
            total.format(),
            style: TextStyle(
              fontFamily: kMono,
              fontSize: 13,
              color: count > 0 ? p.t1 : p.t4,
            ),
          ),
        ],
      ),
    );
  }
}

/// Direction A: the drawer as an instrument. A gauge for expected against
/// counted, the difference as the loudest number, compact money blocks, and the
/// transactions on a running timeline.
class ShiftInstrumentView extends StatefulWidget {
  const ShiftInstrumentView({
    super.key,
    required this.movements,
    required this.onRefresh,
    this.session,
    this.denominations = const [],
    this.loading = false,
    this.error,
    this.openOrders = 0,
    this.onShowOrders,
    this.onClose,
    this.onOpen,
    this.onMovement,
    this.onXReport,
  });

  final CashSession? session;
  final VoidCallback? onXReport;
  final List<CashMovement> movements;
  final List<Denomination> denominations;
  final VoidCallback? onMovement;
  final VoidCallback onRefresh;
  final bool loading;
  final String? error;
  final int openOrders;
  final VoidCallback? onShowOrders;
  final void Function(Money countedCash, Map<int, int> counts)? onClose;
  final Future<void> Function(Money openingFloat)? onOpen;

  @override
  State<ShiftInstrumentView> createState() => _ShiftInstrumentViewState();
}

class _ShiftInstrumentViewState extends State<ShiftInstrumentView>
    with ShiftDraft<ShiftInstrumentView> {
  @override
  List<Denomination> get denominations => widget.denominations;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final session = widget.session;
    if (session == null) {
      return ShiftView(
        session: null,
        movements: widget.movements,
        denominations: widget.denominations,
        onRefresh: widget.onRefresh,
        loading: widget.loading,
        error: widget.error,
        onOpen: widget.onOpen,
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _main(p, session)),
        const SizedBox(width: 12),
        SizedBox(width: 372, child: _drawer(p, session)),
      ],
    );
  }

  Widget _main(Palette p, CashSession session) {
    final expected = session.expectedCash;
    final countedMoney = counted;
    final difference = countedMoney - expected;
    final showDifference = countedEntered;

    return Column(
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
                  '${_time(session.openedAt)} · ${session.openedByName ?? ''}'
                  '${session.deviceName == null ? '' : ' · ${session.deviceName}'}',
                  style: T.tiny.copyWith(color: p.t4),
                ),
              ],
            ),
            const Spacer(),
            _statusChip(p, session),
            const SizedBox(width: 8),
            if (widget.onMovement != null) ...[
              SoftButton(
                label: 'حركة نقدية',
                height: 48,
                onTap: widget.loading ? null : widget.onMovement,
              ),
              const SizedBox(width: 8),
            ],
            if (widget.onXReport != null) ...[
              SoftButton(
                label: 'تقرير X',
                icon: Icons.print_outlined,
                height: 48,
                onTap: widget.loading ? null : widget.onXReport,
              ),
              const SizedBox(width: 8),
            ],
            DirectionTap(
              width: 48,
              height: 48,
              radius: R.chip,
              onTap: widget.loading ? null : widget.onRefresh,
              child: Icon(Icons.refresh, size: 18, color: p.t2),
            ),
          ],
        ),
        if (widget.openOrders > 0) ...[
          const SizedBox(height: 10),
          _openOrdersBanner(p),
        ],
        const SizedBox(height: 12),
        _gaugeCard(
          p,
          session,
          expected,
          countedMoney,
          difference,
          showDifference,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _instrument(
                p,
                'مبيعات الوردية',
                session.salesTotal,
                note: 'كاش وبطاقة',
                filled: 1,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _instrument(
                p,
                'كاش في الدرج',
                session.cashSales,
                note: 'داخل الدرج',
                filled: 0.72,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _instrument(
                p,
                'الطلبات',
                null,
                number: '${session.ordersCount}',
                note: 'طلب',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _instrument(
                p,
                'متوسط الطلب',
                session.ordersCount == 0
                    ? Money.zero
                    : Money(session.salesTotal.minor ~/ session.ordersCount),
                note: 'لكل طلب',
                filled: 0.48,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(child: _timeline(p, session)),
      ],
    );
  }

  Widget _statusChip(Palette p, CashSession session) {
    final open = session.isOpen;
    final color = open ? Palette.accent : p.t4;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: open ? Palette.accent.withValues(alpha: 0.12) : p.w04,
        borderRadius: BorderRadius.circular(R.pill),
        border: Border.all(
          color: open ? Palette.accent.withValues(alpha: 0.4) : p.w06,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            open ? 'مفتوحة' : 'مقفولة',
            style: T.tiny.copyWith(
              color: open ? Palette.accent : p.t3,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _openOrdersBanner(Palette p) {
    return Tappable(
      onTap: widget.onShowOrders,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Palette.accent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(R.chip),
          border: Border.all(color: Palette.accent.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.receipt_long_outlined, size: 16, color: Palette.accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'يوجد ${widget.openOrders} طلبات مفتوحة: يُفضل إغلاقها أو تحويلها للوردية التالية قبل الإغلاق.',
                style: T.small.copyWith(color: p.t2, fontSize: 12),
              ),
            ),
            Icon(Icons.chevron_left, size: 16, color: p.t4),
          ],
        ),
      ),
    );
  }

  /// The gauge: expected is the full track, counted fills it. A shortfall is
  /// what the bar is missing, drawn in red so it reads before any number.
  Widget _gaugeCard(
    Palette p,
    CashSession session,
    Money expected,
    Money countedMoney,
    Money difference,
    bool showDifference,
  ) {
    final ratio = expected.minor <= 0
        ? (countedMoney.minor > 0 ? 1.0 : 0.0)
        : (countedMoney.minor / expected.minor).clamp(0.0, 1.0);
    final short = difference.minor < 0;
    final fillColor = !showDifference
        ? p.w14
        : (short ? kShort : (difference.minor > 0 ? kOver : Palette.accent));

    return CardBox(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الفرق',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                  ),
                  const SizedBox(height: 2),
                  showDifference
                      ? MoneyText(
                          difference,
                          symbol: true,
                          style: TextStyle(
                            fontFamily: kMono,
                            fontSize: 40,
                            fontWeight: FontWeight.w700,
                            height: 1.05,
                            color: short
                                ? kShort
                                : (difference.minor > 0 ? kOver : p.t1),
                          ),
                        )
                      // A dash reads as a broken value. The state gets words
                      // and the weight of a chip, so nobody counts it as money.
                      : Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: p.w04,
                            borderRadius: BorderRadius.circular(R.pill),
                            border: Border.all(color: p.w06),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.edit_outlined, size: 15, color: p.t3),
                              const SizedBox(width: 7),
                              Text(
                                'لم يُعدّ بعد',
                                style: T.small.copyWith(
                                  color: p.t3,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                ],
              ),
              const Spacer(),
              _figure(p, 'المتوقع', expected),
              const SizedBox(width: 22),
              _figure(p, 'المعدود', countedMoney, strong: showDifference),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, box) {
              final width = box.maxWidth;
              final fill = width * ratio;
              return SizedBox(
                height: 14,
                child: Stack(
                  children: [
                    Container(
                      width: width,
                      height: 14,
                      decoration: BoxDecoration(
                        color: p.w06,
                        borderRadius: BorderRadius.circular(R.pill),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: fill,
                      height: 14,
                      decoration: BoxDecoration(
                        color: fillColor,
                        borderRadius: BorderRadius.circular(R.pill),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                showDifference
                    ? (short
                          ? 'ناقص ${(expected - countedMoney).format()} ج.م عن المتوقع'
                          : (difference.minor > 0
                                ? 'زيادة ${difference.format()} ج.م عن المتوقع'
                                : 'الدرج مطابق للمتوقع'))
                    : 'ابدأ العدّ ليظهر الفرق',
                style: T.tiny.copyWith(color: p.t4, fontSize: 11),
              ),
              const Spacer(),
              Text(
                '${(ratio * 100).round()}%',
                style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.t4),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _figure(Palette p, String label, Money value, {bool strong = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
        const SizedBox(height: 3),
        MoneyText(
          value,
          symbol: true,
          style: TextStyle(
            fontFamily: kMono,
            fontSize: strong ? 17 : 15,
            fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
            color: strong ? p.t1 : p.t3,
          ),
        ),
      ],
    );
  }

  Widget _instrument(
    Palette p,
    String label,
    Money? value, {
    String? number,
    String note = '',
    double filled = 0,
  }) {
    return CardBox(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
          const SizedBox(height: 6),
          if (value != null)
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: MoneyText(
                value,
                symbol: true,
                style: TextStyle(
                  fontFamily: kMono,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: p.t1,
                ),
              ),
            )
          else
            Text(
              number ?? '',
              style: TextStyle(
                fontFamily: kMono,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: p.t1,
              ),
            ),
          const SizedBox(height: 8),
          // A thin bar keeps the four blocks reading as one instrument panel.
          LayoutBuilder(
            builder: (context, box) => Stack(
              children: [
                Container(
                  height: 3,
                  width: box.maxWidth,
                  decoration: BoxDecoration(
                    color: p.w06,
                    borderRadius: BorderRadius.circular(R.pill),
                  ),
                ),
                Container(
                  height: 3,
                  width: box.maxWidth * filled.clamp(0.0, 1.0),
                  decoration: BoxDecoration(
                    color: Palette.accent.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(R.pill),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(note, style: T.tiny.copyWith(color: p.t4, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _timeline(Palette p, CashSession session) {
    final rows = [...widget.movements];
    rows.sort((a, b) => (a.at ?? DateTime(0)).compareTo(b.at ?? DateTime(0)));
    var running = Money.zero;
    final lines = <(CashMovement, Money)>[];
    for (final movement in rows) {
      running = running + movement.amount;
      lines.add((movement, running));
    }
    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('حركات الدرج', style: T.h3.copyWith(color: p.t1)),
              const SizedBox(width: 8),
              Text(
                '${lines.length} حركة',
                style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
              ),
              const Spacer(),
              Text(
                'الرصيد الجاري',
                style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: lines.isEmpty
                ? const EmptyState(
                    message: 'لا حركات على الدرج في هذه الوردية.',
                    icon: Icons.timeline_outlined,
                  )
                : ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: lines.length,
                    itemBuilder: (context, index) {
                      final (movement, balance) = lines[index];
                      final isLast = index == lines.length - 1;
                      final positive = movement.amount.minor >= 0;
                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                const SizedBox(height: 14),
                                Container(
                                  width: 9,
                                  height: 9,
                                  decoration: BoxDecoration(
                                    color: positive
                                        ? Palette.accent
                                        : kShort.withValues(alpha: 0.7),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                if (!isLast)
                                  Expanded(
                                    child: Container(width: 1.5, color: p.w06),
                                  ),
                              ],
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          movement.kindLabel,
                                          style: T.small.copyWith(
                                            color: p.t1,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          _time(movement.at),
                                          style: TextStyle(
                                            fontFamily: kMono,
                                            fontSize: 10.5,
                                            color: p.t4,
                                          ),
                                        ),
                                        if (movement.reasonLabel !=
                                                movement.kindLabel &&
                                            movement
                                                .reasonLabel
                                                .isNotEmpty) ...[
                                          const SizedBox(width: 8),
                                          Text(
                                            movement.reasonLabel,
                                            style: T.tiny.copyWith(
                                              color: p.t4,
                                              fontSize: 10.5,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${positive ? '+' : ''}${movement.amount.format()}',
                                  style: TextStyle(
                                    fontFamily: kMono,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: positive ? kOver : kShort,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  balance.format(),
                                  style: TextStyle(
                                    fontFamily: kMono,
                                    fontSize: 11,
                                    color: p.t4,
                                  ),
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

  Widget _drawer(Palette p, CashSession session) {
    final expected = session.expectedCash;
    final countedMoney = counted;
    final difference = countedMoney - expected;
    final hasDifference = difference.minor != 0;
    final canClose = countedEntered && (!hasDifference || reason != null);

    return CardBox(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('جرد الدرج', style: T.h3.copyWith(color: p.t1)),
              const Spacer(),
              Text(
                '${sortedDenominations.length} فئة',
                style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'عدّ الفكة والورق، والإجمالي يُحسب تلقائيًا.',
            style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final denomination in sortedDenominations)
                    DirectionDenominationRow(
                      denomination: denomination,
                      count: countOf(denomination.id),
                      onStep: (delta) => step(denomination.id, delta),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: countedEntered && hasDifference
                  ? (difference.minor < 0 ? kShort : kOver).withValues(
                      alpha: 0.10,
                    )
                  : p.card,
              borderRadius: BorderRadius.circular(R.card),
              border: Border.all(
                color: countedEntered && hasDifference
                    ? (difference.minor < 0 ? kShort : kOver).withValues(
                        alpha: 0.35,
                      )
                    : p.w06,
              ),
            ),
            child: Column(
              children: [
                _line(p, 'المتوقع', expected, size: 12),
                const SizedBox(height: 4),
                _line(p, 'المعدود', countedMoney, size: 12, strong: true),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      countedEntered && hasDifference
                          ? (difference.minor < 0 ? 'عجز' : 'زيادة')
                          : 'الفرق',
                      style: T.tiny.copyWith(
                        color: countedEntered && hasDifference
                            ? (difference.minor < 0 ? kShort : kOver)
                            : p.t4,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    countedEntered && hasDifference
                        ? Text(
                            difference.format(),
                            style: TextStyle(
                              fontFamily: kMono,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: difference.minor < 0 ? kShort : kOver,
                            ),
                          )
                        : Text(
                            '—',
                            style: TextStyle(
                              fontFamily: kMono,
                              fontSize: 15,
                              color: p.t4,
                            ),
                          ),
                  ],
                ),
              ],
            ),
          ),
          if (countedEntered && hasDifference) ...[
            const SizedBox(height: 10),
            SectionLabel('سبب الفرق (مطلوب)'),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.end,
              children: [
                for (final option in const [
                  'خطأ في الباقي',
                  'فكة ناقصة',
                  'سبب آخر',
                ])
                  DirectionTap(
                    height: 40,
                    radius: R.pill,
                    color: reason == option
                        ? Palette.accent.withValues(alpha: 0.14)
                        : p.card,
                    border: reason == option
                        ? Palette.accent.withValues(alpha: 0.45)
                        : p.w06,
                    onTap: () => chooseReason(option),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        option,
                        style: T.tiny.copyWith(
                          color: reason == option ? Palette.accent : p.t3,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          DirectionTap(
            height: 52,
            radius: R.chip,
            color: canClose ? Palette.accent : null,
            border: canClose ? Palette.accent : null,
            onTap: canClose
                ? () =>
                      _confirmClose(context, expected, countedMoney, difference)
                : null,
            child: Text(
              !countedEntered
                  ? 'أدخل العدّ أولًا'
                  : (hasDifference && reason == null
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

  Widget _line(
    Palette p,
    String label,
    Money value, {
    double size = 12,
    bool strong = false,
  }) {
    return Row(
      children: [
        Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
        const Spacer(),
        MoneyText(
          value,
          symbol: true,
          style: TextStyle(
            fontFamily: kMono,
            fontSize: strong ? size + 5 : size,
            fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
            color: strong ? p.t1 : p.t3,
          ),
        ),
      ],
    );
  }

  Future<void> _confirmClose(
    BuildContext context,
    Money expected,
    Money countedMoney,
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
          'المتوقع ${expected.format()} ج.م، المعدود ${countedMoney.format()} ج.م، '
          'الفرق ${difference.format()} ج.م.',
          style: T.small.copyWith(color: p.t3, height: 1.6),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        actions: [
          DirectionTap(
            width: 110,
            height: 48,
            onTap: () => Navigator.of(context).pop(false),
            child: Text(
              'إلغاء',
              style: T.small.copyWith(color: p.t2, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 8),
          DirectionTap(
            width: 170,
            height: 48,
            color: Palette.accent,
            border: Palette.accent,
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
      widget.onClose?.call(countedMoney, Map<int, int>.from(counts));
    }
  }
}

String _time(DateTime? value) {
  if (value == null) return '—';
  final local = value.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
