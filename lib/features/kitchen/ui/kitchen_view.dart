import 'package:flutter/material.dart';

import '../../../core/arabic_date.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/models.dart';

class KitchenView extends StatelessWidget {
  const KitchenView({
    super.key,
    required this.tickets,
    required this.onRefresh,
    this.loading = false,
    this.error,
    this.now,
    this.onAdvance,
    this.station = 'كل الأقسام',
  });

  final List<Kot> tickets;
  final VoidCallback onRefresh;
  final bool loading;
  final String? error;
  final DateTime? now;
  final ValueChanged<Kot>? onAdvance;
  final String station;

  static const _stations = [
    'كل الأقسام',
    'المشويات',
    'المطبخ الساخن',
    'السلطات والحلو',
    'المشروبات',
  ];

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final date = now ?? DateTime.now();
    final fresh = tickets.where((t) => _stage(t) == 0).toList();
    final cooking = tickets.where((t) => _stage(t) == 1).toList();
    final ready = tickets.where((t) => _stage(t) == 2).toList();
    final late = tickets.where((t) => t.ageMinutes >= 20).length;
    final average = tickets.isEmpty
        ? 0
        : (tickets.map((t) => t.ageMinutes).reduce((a, b) => a + b) /
                tickets.length)
            .round();
    int countOf(String name) => name == 'كل الأقسام'
        ? tickets.length
        : tickets.where((t) => (t.placeName ?? '') == name).length;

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
                  Text('شاشة المطبخ', style: T.h2.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text(
                    '${tickets.length} تذاكر مفتوحة · متوسط التحضير $average د',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              for (final name in _stations) ...[
                _stationChip(context, p, name, countOf(name)),
                const SizedBox(width: 6),
              ],
              if (late > 0) ...[
                _lateChip(context, p, late),
                const SizedBox(width: 6),
              ],
              SoftButton(
                  label: 'استرجاع آخر تذكرة', height: 32, onTap: () {}),
              const Spacer(),
              Num(ArabicDate.clock(date),
                  style: T.moneyBig.copyWith(fontSize: 26, color: p.t1)),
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
                              child: _column(context, p, 'جديدة', fresh,
                                  const Color(0xFFF0A32C), 0)),
                          const SizedBox(width: 12),
                          Expanded(
                              child: _column(context, p, 'قيد التحضير', cooking,
                                  const Color(0xFF8B5CF6), 1)),
                          const SizedBox(width: 12),
                          Expanded(
                              child: _column(context, p, 'جاهزة للتقديم', ready,
                                  const Color(0xFF2FA36B), 2)),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _stationChip(
      BuildContext context, Palette p, String name, int count) {
    final active = name == station;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: active ? p.t1 : p.card,
        borderRadius: BorderRadius.circular(R.chip),
        border: Border.all(color: active ? p.t1 : p.w06),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name,
              style: T.tiny.copyWith(
                  color: active ? p.bg : p.t3,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: active ? p.bg.withValues(alpha: 0.18) : p.w06,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text('$count',
                style: T.tiny.copyWith(
                    color: active ? p.bg : p.t4,
                    fontSize: 10,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _lateChip(BuildContext context, Palette p, int late) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFE85D3D).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(R.chip),
        border: Border.all(color: const Color(0xFFE85D3D).withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('متأخرة',
              style: T.tiny.copyWith(
                  color: const Color(0xFFC7401F),
                  fontSize: 11,
                  fontWeight: FontWeight.w700)),
          const SizedBox(width: 5),
          Num('$late',
              style: T.tiny.copyWith(
                  color: const Color(0xFFC7401F),
                  fontSize: 11,
                  fontWeight: FontWeight.w700)),
          const SizedBox(width: 4),
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
                color: Color(0xFFE85D3D), shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }

  Widget _column(BuildContext context, Palette p, String label, List<Kot> rows,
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
                      message: stage == 0
                          ? 'لا تذاكر جديدة.'
                          : stage == 1
                              ? 'لا تذاكر قيد التحضير.'
                              : 'لا تذاكر جاهزة.',
                      icon: Icons.kitchen_outlined,
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        for (final ticket in rows)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _TicketCard(
                              ticket: ticket,
                              stage: stage,
                              onAdvance: () => onAdvance?.call(ticket),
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

  static int _stage(Kot ticket) {
    final status = ticket.status.toLowerCase();
    if (ticket.isReady || status == 'served') return 2;
    if (status == 'in_kitchen' ||
        status == 'preparing' ||
        status == 'cooking') {
      return 1;
    }
    return 0;
  }
}

class _TicketCard extends StatefulWidget {
  const _TicketCard({
    required this.ticket,
    required this.stage,
    required this.onAdvance,
  });

  final Kot ticket;
  final int stage;
  final VoidCallback onAdvance;

  @override
  State<_TicketCard> createState() => _TicketCardState();
}

class _TicketCardState extends State<_TicketCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final ticket = widget.ticket;
    final age = ticket.ageMinutes;
    final strip = age >= 20
        ? const Color(0xFFE85D3D)
        : age >= 10
            ? const Color(0xFFF0A32C)
            : const Color(0xFF2FA36B);

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(R.card),
          border: Border.all(
              color: _hover ? p.w14 : p.w06, width: _hover ? 1.2 : 1),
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: strip.withValues(alpha: 0.10),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(R.card)),
              ),
              child: Row(
                children: [
                  StatusPill(
                    label: widget.stage == 0
                        ? 'جديدة'
                        : widget.stage == 1
                            ? 'قيد التحضير'
                            : 'جاهزة',
                    tone: widget.stage == 0
                        ? PillTone.warn
                        : widget.stage == 1
                            ? PillTone.info
                            : PillTone.good,
                    fontSize: 10,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      [
                        if (ticket.orderTypeName != null) ticket.orderTypeName!,
                        if (ticket.tableName != null) 'طاولة ${ticket.tableName}',
                        if (ticket.customerName != null) ticket.customerName!,
                      ].join(' '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.label.copyWith(color: p.t1, fontSize: 12.5),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: strip.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Num('$age د',
                        style: T.tiny.copyWith(
                            color: strip, fontSize: 10.5,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '#${ticket.number} تذكرة · طلب #${ticket.orderNumber}'
                    '${ticket.placeName != null ? ' · ${ticket.placeName}' : ''}',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 10),
                  ),
                  const SizedBox(height: 8),
                  for (final item in ticket.items) _itemRow(context, p, item),
                  const SizedBox(height: 6),
                  _action(context, p),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemRow(BuildContext context, Palette p, KotItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.w06,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Num('${item.quantity}',
                style: T.tiny.copyWith(
                    color: p.t2, fontSize: 10.5, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: T.label.copyWith(color: p.t1, fontSize: 12)),
                if (item.modifiers.isNotEmpty)
                  Text(item.modifiers.join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.tiny.copyWith(
                          color: Palette.accent, fontSize: 10)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          StatusPill(
            label: item.statusLabel,
            tone: item.isDone ? PillTone.good : PillTone.neutral,
            fontSize: 9.5,
          ),
        ],
      ),
    );
  }

  Widget _action(BuildContext context, Palette p) {
    final label = widget.stage == 0
        ? 'بدء التحضير'
        : widget.stage == 1
            ? 'التذكرة جاهزة'
            : 'تم التقديم';
    final color = widget.stage == 0
        ? Palette.accent
        : widget.stage == 1
            ? const Color(0xFF2FA36B)
            : p.t1;
    return GestureDetector(
      onTap: widget.onAdvance,
      child: Container(
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(R.chip),
        ),
        child: Text(label,
            style: T.label.copyWith(
                color: widget.stage == 2 ? p.bg : Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700)),
      ),
    );
  }
}
