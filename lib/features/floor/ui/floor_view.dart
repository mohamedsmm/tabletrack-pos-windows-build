import 'package:flutter/material.dart';

import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../orders/domain/models.dart';
import '../domain/models.dart';

class FloorView extends StatelessWidget {
  const FloorView({
    super.key,
    required this.tables,
    this.reservations = const [],
    this.loading = false,
    this.error,
    this.selected,
    this.order,
    this.onlineOrder,
    this.onSelect,
    this.onAddItems,
    this.onPay,
    this.onBill,
    this.onSplit,
    this.onMove,
    this.onMerge,
    this.onAcknowledge,
    this.onRefresh,
  });

  final List<PosTable> tables;
  final List<Reservation> reservations;
  final bool loading;
  final String? error;
  final PosTable? selected;
  final PosOrder? order;
  final PosOrder? onlineOrder;
  final ValueChanged<PosTable>? onSelect;
  final ValueChanged<PosTable>? onAddItems;
  final ValueChanged<PosTable>? onPay;
  final ValueChanged<PosTable>? onBill;
  final ValueChanged<PosTable>? onSplit;
  final ValueChanged<PosTable>? onMove;
  final ValueChanged<PosTable>? onMerge;
  final ValueChanged<PosOrder>? onAcknowledge;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final current = selected ?? (tables.isEmpty ? null : tables.first);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _Canvas(
          tables: tables,
          reservations: reservations,
          selected: selected,
          onlineOrder: onlineOrder,
          loading: loading,
          error: error,
          onRefresh: onRefresh,
          onSelect: onSelect,
          onAcknowledge: onAcknowledge,
        )),
        const SizedBox(width: 12),
        SizedBox(width: 392, child: _detail(context, p, current)),
      ],
    );
  }

  Widget _detail(BuildContext context, Palette p, PosTable? table) {
    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: table == null
          ? const EmptyState(
              message: 'اختر طاولة لعرض تفاصيلها.',
              icon: Icons.table_restaurant_outlined,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    StatusPill(
                      label: table.isRunning
                          ? 'مشغولة'
                          : table.isLocked
                              ? 'ويتر آخر'
                              : 'فارغة',
                      tone: table.isRunning
                          ? PillTone.accent
                          : table.isLocked
                              ? PillTone.info
                              : PillTone.neutral,
                      fontSize: 10.5,
                    ),
                    const Spacer(),
                    Text('طاولة ${table.label}', style: T.h2.copyWith(color: p.t1)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${table.areaName ?? 'الصالة الرئيسية'} · ${table.seats} مقاعد',
                  textAlign: TextAlign.end,
                  style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: _metaTile(p, 'الأفراد', '${table.pax} من ${table.seats}')),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _metaTile(
                            p, 'الويتر', table.waiterName ?? table.lockedByName ?? '—')),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _metaTile(p, 'المدة', '${table.runningMinutes} دقيقة')),
                  ],
                ),
                const SizedBox(height: 12),
                if (table.isRunning)
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    decoration: BoxDecoration(
                      color: p.card,
                      borderRadius: BorderRadius.circular(R.card),
                      border: Border.all(color: p.w06),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            StatusPill(
                                label: table.hasKot ? 'أرسل للمطبخ' : 'حساب مفتوح',
                                tone:
                                    table.hasKot ? PillTone.good : PillTone.neutral,
                                fontSize: 10),
                            const Spacer(),
                            Text('#${order?.orderNumber ?? table.orderNumber ?? '—'}',
                                style:
                                    T.label.copyWith(color: p.t1, fontSize: 12.5)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (order != null && order!.items.isNotEmpty) ...[
                          for (final line in order!.items)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Row(
                                children: [
                                  Num('${line.quantity}×',
                                      style: T.tiny.copyWith(
                                          color: p.t3, fontSize: 11)),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(line.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: T.label.copyWith(
                                            color: p.t1, fontSize: 12)),
                                  ),
                                  MoneyText(line.price,
                                      style: T.tiny.copyWith(
                                          color: p.t2, fontSize: 11.5)),
                                ],
                              ),
                            ),
                          const SizedBox(height: 4),
                          Divider(color: p.w06, height: 1),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text('الخدمة والضرائب',
                                  style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
                              const Spacer(),
                              MoneyText(_extras(order!),
                                  style:
                                      T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
                            ],
                          ),
                          const SizedBox(height: 6),
                        ],
                        Row(
                          children: [
                            MoneyText(order?.total ?? table.runningTotal,
                                style: T.money.copyWith(fontSize: 18), symbol: true),
                            const Spacer(),
                            Text('الإجمالي',
                                style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.card,
                      borderRadius: BorderRadius.circular(R.card),
                      border: Border.all(color: p.w06),
                    ),
                    child: Text('الطاولة فارغة وجاهزة للاستخدام.',
                        style: T.small.copyWith(color: p.t5)),
                  ),
                if (onAddItems != null) ...[
                  const SizedBox(height: 10),
                  PrimaryButton(
                    label: 'إضافة أصناف للطلب',
                    height: 44,
                    onTap: () => onAddItems!(table),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final (label, action) in [
                      ('الحساب', onBill),
                      ('تقسيم', onSplit),
                      ('نقل', onMove),
                      ('دمج', onMerge),
                    ])
                      if (action != null)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(end: 6),
                            child: SoftButton(label: label, height: 38, onTap: () => action(table)),
                          ),
                        ),
                  ],
                ),
                if (onPay != null) ...[
                  const SizedBox(height: 8),
                  _DarkButton(
                    label: 'تحصيل الحساب وتحرير الطاولة',
                    onTap: () => onPay!(table),
                  ),
                ],
                const SizedBox(height: 14),
                SectionLabel('حجوزات اليوم'),
                const SizedBox(height: 6),
                Expanded(
                  child: SingleChildScrollView(
                    child: reservations.isEmpty
                        ? Text('لا حجوزات اليوم.',
                            style: T.tiny.copyWith(color: p.t5, fontSize: 11.5))
                        : Column(
                            children: [
                              for (final r in reservations) _reservationRow(p, r),
                            ],
                          ),
                  ),
                ),
              ],
            ),
    );
  }

  Money _extras(PosOrder order) {
    final lines = order.items.fold<int>(0, (sum, line) => sum + line.price.minor);
    return Money(order.total.minor - lines);
  }

  Widget _metaTile(Palette p, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.w06),
      ),
      child: Column(
        children: [
          Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
          const SizedBox(height: 2),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.label.copyWith(color: p.t1, fontSize: 12.5)),
        ],
      ),
    );
  }

  Widget _reservationRow(Palette p, Reservation r) {
    final confirmed = r.statusLabel == 'مؤكد' || r.statusLabel == 'وصل';
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.w06),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(r.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.label.copyWith(color: p.t1, fontSize: 12)),
                  Text('طاولة ${r.tableCode} · ${r.partySize} أفراد',
                      style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusPill(
              label: r.statusLabel,
              tone: confirmed ? PillTone.good : PillTone.neutral,
              fontSize: 10,
            ),
            const SizedBox(width: 8),
            Num(r.time,
                style: T.tiny.copyWith(
                    color: p.t2, fontSize: 11.5, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}


class _Canvas extends StatefulWidget {
  const _Canvas({
    required this.tables,
    required this.reservations,
    required this.selected,
    required this.onlineOrder,
    required this.loading,
    required this.error,
    required this.onRefresh,
    required this.onSelect,
    required this.onAcknowledge,
  });

  final List<PosTable> tables;
  final List<Reservation> reservations;
  final PosTable? selected;
  final PosOrder? onlineOrder;
  final bool loading;
  final String? error;
  final VoidCallback? onRefresh;
  final ValueChanged<PosTable>? onSelect;
  final ValueChanged<PosOrder>? onAcknowledge;

  @override
  State<_Canvas> createState() => _CanvasState();
}

class _CanvasState extends State<_Canvas> {
  String? _area;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final tables = widget.tables;
    final areas = <String, List<PosTable>>{};
    for (final table in tables) {
      areas.putIfAbsent(table.areaName ?? 'الصالة الرئيسية', () => []).add(table);
    }
    final active = _area ??
        widget.selected?.areaName ??
        (areas.isEmpty ? 'الصالة الرئيسية' : areas.keys.first);
    final shown = areas[active] ?? const <PosTable>[];
    final running = shown.where((t) => t.isRunning).length;
    final free = shown.where((t) => t.state == TableState.available).length;
    final held = shown.where((t) => t.isLocked).length;

    return CardBox(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final entry in areas.entries) ...[
                _areaPill(
                  p,
                  entry.key,
                  '${entry.value.where((t) => t.isRunning).length}/${entry.value.length}',
                  entry.key == active,
                  () => setState(() => _area = entry.key),
                ),
                const SizedBox(width: 6),
              ],
              const Spacer(),
              _countChip(p, 'فارغة', free, p.w25),
              const SizedBox(width: 6),
              _countChip(p, 'مشغولة', running, const Color(0xFFF4B183)),
              const SizedBox(width: 6),
              _countChip(p, 'طلب الحساب', held, const Color(0xFF8FB8F6)),
              const SizedBox(width: 6),
              _countChip(p, 'محجوزة', widget.reservations.length,
                  const Color(0xFF9AD9C0)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الصالة', style: T.h2.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text('$running طاولات مشغولة من ${shown.length}',
                      style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                ],
              ),
              const Spacer(),
              if (widget.onRefresh != null)
                SoftButton(
                    label: 'تحديث',
                    icon: Icons.refresh,
                    height: 30,
                    onTap: widget.onRefresh!),
            ],
          ),
          const SizedBox(height: 10),
          if (widget.onlineOrder != null) ...[
            _onlineBanner(context, p, widget.onlineOrder!),
            const SizedBox(height: 10),
          ],
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: p.bg,
                borderRadius: BorderRadius.circular(R.panel),
              ),
              child: widget.loading
                  ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                  : widget.error != null
                      ? EmptyState(message: widget.error!, icon: Icons.wifi_off)
                      : shown.isEmpty
                          ? const EmptyState(
                              message: 'لا توجد طاولات في هذه الصالة.',
                              icon: Icons.table_restaurant_outlined,
                            )
                          : CustomPaint(
                              painter: _DotGrid(color: p.w07),
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                                child: Wrap(
                                  spacing: 30,
                                  runSpacing: 30,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    for (final table in shown)
                                      _TableCircle(
                                        table: table,
                                        selected: widget.selected?.id == table.id,
                                        onTap: () => widget.onSelect?.call(table),
                                      ),
                                    if (active.contains('الرئيسية'))
                                      const _DashedPlaceholder(label: 'البار'),
                                  ],
                                ),
                              ),
                            ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _areaPill(
      Palette p, String label, String count, bool active, VoidCallback onTap) {
    return Tappable(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: active ? p.t1 : p.card,
            borderRadius: BorderRadius.circular(R.chip),
            border: Border.all(color: active ? p.t1 : p.w06),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label,
                  style: T.tiny.copyWith(
                      color: active ? p.bg : p.t3,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
              const SizedBox(width: 6),
              Num(count,
                  style: T.tiny.copyWith(color: active ? p.bg : p.t4, fontSize: 10.5)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _countChip(Palette p, String label, int count, Color dot) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(R.chip),
        border: Border.all(color: p.w06),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
                color: dot, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 6),
          Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
          const SizedBox(width: 5),
          Num('$count',
              style: T.tiny.copyWith(
                  color: p.t1, fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _onlineBanner(BuildContext context, Palette p, PosOrder online) {
    const blue = Color(0xFF3B82F6);
    final raw = online.createdAt == null
        ? 0
        : DateTime.now().difference(online.createdAt!).inMinutes;
    final minutes = raw < 0 ? 0 : raw;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: blue.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(color: blue.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: blue.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.wifi_tethering, size: 17, color: blue),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'طاولة ${online.tableName ?? '—'} طلب أونلاين · منذ $minutes د'
              '${online.customerName != null ? ' · ${online.customerName}' : ''}',
              style: T.label.copyWith(color: p.t1, fontSize: 12.5),
            ),
          ),
          SoftButton(label: 'عرض الطاولة', height: 32, onTap: () {
            for (final table in widget.tables) {
              if (table.id == online.tableId) widget.onSelect?.call(table);
            }
          }),
          if (widget.onAcknowledge != null) ...[
            const SizedBox(width: 6),
            SoftButton(
                label: 'تمت الاستجابة',
                height: 32,
                onTap: () => widget.onAcknowledge!(online)),
          ],
        ],
      ),
    );
  }
}

class _TableCircle extends StatefulWidget {
  const _TableCircle({
    required this.table,
    required this.selected,
    required this.onTap,
  });

  final PosTable table;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_TableCircle> createState() => _TableCircleState();
}

class _TableCircleState extends State<_TableCircle> {
  bool _hover = false;

  double get _size {
    final seats = widget.table.seats;
    if (seats <= 2) return 88;
    if (seats <= 4) return 104;
    if (seats <= 6) return 118;
    return 132;
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final table = widget.table;
    final running = table.isRunning;
    final locked = table.isLocked;
    final accent = running ? Palette.accent : const Color(0xFF3B82F6);
    final background = widget.selected
        ? Palette.accent.withValues(alpha: 0.14)
        : running
            ? Palette.accent.withValues(alpha: 0.08)
            : locked
                ? const Color(0xFF3B82F6).withValues(alpha: 0.08)
                : p.card;
    final border = widget.selected
        ? p.t1
        : running
            ? Palette.accent.withValues(alpha: 0.35)
            : locked
                ? const Color(0xFF3B82F6).withValues(alpha: 0.35)
                : p.w06;
    final dotCount = table.pax > 0 ? table.pax : table.seats;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: Tappable(
        onTap: widget.onTap,
        child: SizedBox(
          width: _size + 24,
          height: _size + 22,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: _size,
                height: _size,
                decoration: BoxDecoration(
                  color: background,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: border, width: widget.selected ? 2 : 1),
                  boxShadow: _hover || widget.selected
                      ? [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.07),
                              blurRadius: 14,
                              offset: const Offset(0, 4)),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(table.label,
                        style: T.h2.copyWith(color: p.t1, fontSize: 22, height: 1.05)),
                    const SizedBox(height: 2),
                    Text('مقاعد ${table.seats}',
                        style: T.tiny.copyWith(color: p.t4, fontSize: 9.5)),
                    const SizedBox(height: 3),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < dotCount.clamp(1, 8); i++)
                          Container(
                            width: 4,
                            height: 4,
                            margin: const EdgeInsets.symmetric(horizontal: 1.4),
                            decoration: BoxDecoration(
                                color: running || locked ? accent : p.w25,
                                shape: BoxShape.circle),
                          ),
                      ],
                    ),
                    if (running) ...[
                      const SizedBox(height: 3),
                      MoneyText(table.runningTotal,
                          style: T.tiny.copyWith(
                              color: p.t1,
                              fontSize: 10,
                              fontWeight: FontWeight.w700)),
                      Num('${table.runningMinutes} د',
                          style: T.tiny.copyWith(color: accent, fontSize: 9)),
                      if ((table.waiterName ?? '').isNotEmpty)
                        Text(
                          table.waiterName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: T.tiny.copyWith(color: p.t4, fontSize: 9),
                        ),
                    ],
                  ],
                ),
              ),
              if (running)
                Positioned(
                  top: -8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: p.t1,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      table.hasKot ? 'الحساب' : 'طلب جديد',
                      style: T.tiny.copyWith(
                          color: p.bg,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              if (locked)
                Positioned(
                  top: -8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2F6FD0),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('طلب الحساب',
                        style: T.tiny.copyWith(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedPlaceholder extends StatelessWidget {
  const _DashedPlaceholder({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return SizedBox(
      width: 240,
      height: 110,
      child: CustomPaint(
        painter: _DashedBorder(color: p.w14),
        child: Center(
          child: Text(label, style: T.label.copyWith(color: p.t5, fontSize: 12.5)),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(24),
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 6), paint);
        distance += 12;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder oldDelegate) => oldDelegate.color != color;
}

class _DotGrid extends CustomPainter {
  _DotGrid({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (double x = 12; x < size.width; x += 24) {
      for (double y = 12; y < size.height; y += 24) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGrid oldDelegate) => oldDelegate.color != color;
}

class _DarkButton extends StatelessWidget {
  const _DarkButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tappable(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: p.t1,
          borderRadius: BorderRadius.circular(R.chip),
        ),
        child: Text(label,
            maxLines: 1,
            style: T.label.copyWith(
                color: p.bg, fontSize: 12.5, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
