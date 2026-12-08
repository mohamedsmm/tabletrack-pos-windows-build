import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  });

  final List<Kot> tickets;
  final VoidCallback onRefresh;
  final bool loading;
  final String? error;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final date = now ?? DateTime.now();
    final fresh = tickets.where((t) => t.status == 'pending_confirmation').toList();
    final cooking = tickets.where((t) => t.status == 'in_kitchen').toList();
    final ready = tickets.where((t) => t.status == 'food_ready').toList();

    return Panel(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Num(ArabicDate.clock(date), style: T.moneyBig.copyWith(fontSize: 28)),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('شاشة المطبخ', style: T.h1.copyWith(color: p.t1)),
                  Text(
                    '${tickets.length} تذاكر مفتوحة · متوسط التحضير ${_averageAge(tickets)} د',
                    style: T.small.copyWith(color: p.t4),
                  ),
                ],
              ),
              const Spacer(),
              SoftButton(label: 'تحديث', icon: Icons.refresh, height: 42, onTap: onRefresh),
            ],
          ),
          const SizedBox(height: 12),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(error!, style: T.small.copyWith(color: p.bad)),
            ),
          Expanded(
            child: loading && tickets.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _Column(
                          title: 'جديدة',
                          tone: PillTone.warn,
                          tickets: fresh,
                          action: 'بدء التحضير',
                          actionActive: true,
                          emptyMessage: 'لا تذاكر جديدة.',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Column(
                          title: 'قيد التحضير',
                          tone: PillTone.accent,
                          tickets: cooking,
                          action: 'التذكرة جاهزة',
                          actionActive: false,
                          emptyMessage: 'لا تذاكر قيد التحضير.',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Column(
                          title: 'جاهزة للتقديم',
                          tone: PillTone.good,
                          tickets: ready,
                          action: 'تم التقديم',
                          actionActive: false,
                          emptyMessage: 'لا تذاكر جاهزة.',
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  int _averageAge(List<Kot> list) {
    if (list.isEmpty) return 0;
    final total = list.fold<int>(0, (sum, kot) => sum + kot.ageMinutes);
    return (total / list.length).round();
  }
}

class _Column extends StatelessWidget {
  const _Column({
    required this.title,
    required this.tone,
    required this.tickets,
    required this.action,
    required this.actionActive,
    required this.emptyMessage,
  });

  final String title;
  final PillTone tone;
  final List<Kot> tickets;
  final String action;
  final bool actionActive;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return CardBox(
      padding: const EdgeInsets.all(10),
      color: p.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                StatusPill(label: title, tone: tone, dot: true),
                const Spacer(),
                Text('${tickets.length}', style: T.small.copyWith(color: p.t4)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: tickets.isEmpty
                ? EmptyState(message: emptyMessage, icon: Icons.kitchen_outlined)
                : ListView.separated(
                    itemCount: tickets.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) => _Ticket(
                      kot: tickets[index],
                      action: action,
                      actionActive: actionActive,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Ticket extends StatelessWidget {
  const _Ticket({required this.kot, required this.action, required this.actionActive});

  final Kot kot;
  final String action;
  final bool actionActive;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final urgent = kot.ageMinutes >= 20;
    return Panel(
      padding: const EdgeInsets.all(12),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              StatusPill(
                label: '${kot.ageMinutes} د',
                tone: urgent ? PillTone.bad : PillTone.warn,
                fontSize: 11,
              ),
              const SizedBox(width: 6),
              Text(
                [kot.tableName ?? kot.orderTypeName ?? 'توصيل', kot.customerName ?? '']
                    .where((e) => e.isNotEmpty)
                    .join(' · '),
                style: T.small.copyWith(color: p.t2, fontSize: 12.5),
              ),
              const Spacer(),
              Text('تذكرة #${kot.number}',
                  style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in kot.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.w06,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text('${item.quantity}',
                        style: T.tiny.copyWith(color: p.t1, fontSize: 11)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name,
                            style: T.small.copyWith(color: p.t1, fontSize: 13)),
                        if (item.modifiers.isNotEmpty)
                          Text(item.modifiers.join(' · '),
                              style: T.tiny.copyWith(
                                  color: Palette.accent, fontSize: 10.5)),
                        if (item.note != null)
                          Text(item.note!,
                              style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
                      ],
                    ),
                  ),
                  StatusPill(
                    label: item.statusLabel,
                    tone: item.status == 'ready'
                        ? PillTone.good
                        : item.status == 'cooking'
                            ? PillTone.warn
                            : PillTone.neutral,
                    fontSize: 10,
                    height: 22,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          SoftButton(
            label: action,
            height: 42,
            expand: true,
            active: actionActive,
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
