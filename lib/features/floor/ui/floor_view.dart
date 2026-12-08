import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/models.dart';

class FloorView extends StatelessWidget {
  const FloorView({
    super.key,
    required this.tables,
    required this.onRefresh,
    this.loading = false,
    this.error,
  });

  final List<PosTable> tables;
  final VoidCallback onRefresh;
  final bool loading;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final running = tables.where((t) => t.isRunning).length;
    final areas = <String, List<PosTable>>{};
    for (final table in tables) {
      areas.putIfAbsent(table.areaName ?? 'الرئيسية', () => []).add(table);
    }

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
                  Text('الصالة', style: T.h1.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text('${tables.length} طاولة · $running مشغولة',
                      style: T.small.copyWith(color: p.t4)),
                ],
              ),
              const Spacer(),
              const StatusPill(label: 'فاضية', tone: PillTone.neutral, dot: true),
              const SizedBox(width: 6),
              const StatusPill(label: 'مشغولة', tone: PillTone.accent, dot: true),
              const SizedBox(width: 6),
              const StatusPill(label: 'محجوزة', tone: PillTone.info, dot: true),
              const SizedBox(width: 10),
              SoftButton(label: 'تحديث', icon: Icons.refresh, height: 42, onTap: onRefresh),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(R.chip),
            ),
            child: Row(
              children: [
                Icon(Icons.notifications_active_outlined,
                    size: 18, color: const Color(0xFF2563EB)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('طاولة 9 تطلب الويتر · منذ 2 د',
                      style: T.small.copyWith(color: const Color(0xFF2563EB))),
                ),
                StatusPill(label: 'تمت الاستجابة', tone: PillTone.info),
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
            child: loading && tables.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : tables.isEmpty
                    ? const EmptyState(message: 'لا توجد طاولات. تأكد من إعداد الفرع.')
                    : ListView(
                        children: [
                          for (final entry in areas.entries) ...[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: SectionLabel(entry.key),
                            ),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                for (final table in entry.value)
                                  _TableTile(table: table),
                              ],
                            ),
                            const SizedBox(height: 16),
                          ],
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

class _TableTile extends StatelessWidget {
  const _TableTile({required this.table});

  final PosTable table;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final (bg, border, text) = switch (table.state) {
      TableState.running => (
          Palette.accent.withValues(alpha: 0.10),
          Palette.accent,
          p.t1
        ),
      TableState.lockedByOther => (p.card, p.w14, p.t2),
      TableState.lockedByMe => (p.card, p.w14, p.t2),
      TableState.available => (p.panel, p.w08, p.t2),
    };
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(table.code, style: T.h2.copyWith(color: text, fontSize: 22)),
          const SizedBox(height: 2),
          Text(
            table.isRunning ? '${table.runningTotal.format()} ج.م' : '${table.seats} مقاعد',
            style: T.tiny.copyWith(color: p.t4, fontSize: 11),
          ),
          if (table.pax > 0) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < table.pax.clamp(0, 6); i++)
                  Container(
                    width: 4,
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: table.isRunning ? Palette.accent : p.t5,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class TableDetailPanel extends StatelessWidget {
  const TableDetailPanel({super.key, this.table, this.reservations = const []});

  final PosTable? table;
  final List<Reservation> reservations;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final current = table;
    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(current == null ? 'الصالة' : 'طاولة ${current.code}',
                  style: T.h1.copyWith(color: p.t1)),
              const Spacer(),
              if (current != null)
                StatusPill(
                  label: current.isRunning ? 'مشغولة' : 'فاضية',
                  tone: current.isRunning ? PillTone.accent : PillTone.neutral,
                  dot: true,
                ),
            ],
          ),
          if (current != null) ...[
            const SizedBox(height: 2),
            Text('${current.areaName ?? 'الصالة الرئيسية'} · ${current.seats} مقاعد',
                style: T.small.copyWith(color: p.t4)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _Tile(label: 'الأفراد', value: '${current.pax} من ${current.seats}')),
                const SizedBox(width: 8),
                Expanded(child: _Tile(label: 'الويتر', value: current.waiterName ?? '—')),
                const SizedBox(width: 8),
                Expanded(child: _Tile(label: 'المدة', value: '${current.runningMinutes} دقيقة')),
              ],
            ),
            const SizedBox(height: 12),
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(current.orderNumber ?? 'لا يوجد حساب',
                          style: T.label.copyWith(color: p.t1)),
                      const Spacer(),
                      if (current.orderNumber != null)
                        StatusPill(label: 'حساب مفتوح', tone: PillTone.neutral),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text('الإجمالي', style: T.small.copyWith(color: p.t4)),
                      const Spacer(),
                      MoneyText(current.runningTotal,
                          style: T.moneyBig.copyWith(fontSize: 22), symbol: true),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            PrimaryButton(label: 'إضافة أصناف للطلب', height: 50, expand: true, onTap: () {}),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: SoftButton(label: 'طباعة الحساب', height: 44, onTap: () {})),
                const SizedBox(width: 6),
                Expanded(child: SoftButton(label: 'تقسيم', height: 44, onTap: () {})),
                const SizedBox(width: 6),
                Expanded(child: SoftButton(label: 'نقل', height: 44, onTap: () {})),
              ],
            ),
            const SizedBox(height: 8),
            SoftButton(
              label: 'تحصيل الحساب وتحرير الطاولة',
              height: 50,
              expand: true,
              active: true,
              onTap: () {},
            ),
          ],
          const SizedBox(height: 16),
          SectionLabel('حجوزات اليوم'),
          const SizedBox(height: 8),
          Expanded(
            child: reservations.isEmpty
                ? const EmptyState(message: 'لا حجوزات اليوم.')
                : ListView.separated(
                    itemCount: reservations.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final reservation = reservations[index];
                      return CardBox(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            Num(reservation.time,
                                style: T.label.copyWith(color: p.t2, fontSize: 13)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(reservation.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: T.small.copyWith(color: p.t1)),
                                  Text(
                                    'طاولة ${reservation.tableCode} · ${reservation.partySize} أفراد',
                                    style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            StatusPill(label: reservation.statusLabel, tone: PillTone.info),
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

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.value});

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
