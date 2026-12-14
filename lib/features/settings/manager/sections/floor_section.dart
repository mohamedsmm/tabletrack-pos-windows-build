import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/admin_dialogs.dart';
import '../../../../core/ui/widgets.dart';
import '../../../floor/data/local_floor_settings.dart';
import '../../../floor/domain/models.dart';

/// الصالات والطاولات من جداول الجهاز، مع ما لم يُرفع بعد وآخر رفض.
typedef LocalFloor = ({
  List<Area> areas,
  List<PosTable> tables,
  int pending,
  String? error,
});

final localFloorProvider = FutureProvider.autoDispose<LocalFloor>((ref) async {
  final services = ref.read(servicesProvider);
  final local = LocalFloorSettings(services.db, services.api);
  try {
    final areas = await local.loadAreas();
    final tables = await local.loadTables();
    return (
      areas: areas,
      tables: tables,
      pending: await local.pendingCount(),
      error: await local.lastError(),
    );
  } catch (_) {
    return (areas: const <Area>[], tables: const <PosTable>[], pending: 0, error: null);
  }
});

class AreasSection extends ConsumerWidget {
  const AreasSection({super.key});

  Future<void> _run(WidgetRef ref, Future<void> Function(LocalFloorSettings repo) call) async {
    final services = ref.read(servicesProvider);
    final notice = ref.read(noticeProvider.notifier);
    try {
      await call(LocalFloorSettings(services.db, services.api));
      notice.show('تم الحفظ على الجهاز.', isSuccess: true);
    } catch (error) {
      notice.show('تعذّر الحفظ: $error', isError: true);
    }
    ref.invalidate(localFloorProvider);
  }

  bool _allowed(WidgetRef ref, String permission) {
    if (ref.read(sessionProvider).can(permission)) return true;
    ref.read(noticeProvider.notifier).show('لا تملك صلاحية تنفيذ هذا الإجراء.', isError: true);
    return false;
  }

  Future<void> _editArea(BuildContext context, WidgetRef ref, [Area? area]) async {
    if (!_allowed(ref, area == null ? 'Create Area' : 'Update Area')) return;
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _AreaDialog(initial: area?.name ?? ''),
    );
    if (name == null || name.trim().isEmpty) return;
    await _run(ref, (repo) => repo.saveArea(id: area?.id, name: name.trim()));
  }

  Future<void> _deleteArea(BuildContext context, WidgetRef ref, Area area) async {
    if (!_allowed(ref, 'Delete Area')) return;
    final confirmed = await askConfirm(
      context,
      title: 'حذف ${area.name}',
      message: 'لا يمكن حذف صالة بها طاولات.',
    );
    if (!confirmed) return;
    await _run(ref, (repo) => repo.deleteArea(area.id));
  }

  Future<void> _editTable(
    BuildContext context,
    WidgetRef ref,
    List<Area> areas, [
    PosTable? table,
  ]) async {
    if (!_allowed(ref, table == null ? 'Create Table' : 'Update Table')) return;
    final result = await showDialog<(String, int?, int)>(
      context: context,
      builder: (context) => _TableDialog(areas: areas, table: table),
    );
    if (result == null || result.$1.trim().isEmpty) return;
    await _run(
      ref,
      (repo) => repo.saveTable(
        id: table?.id,
        code: result.$1.trim(),
        areaId: result.$2,
        seats: result.$3,
      ),
    );
  }

  Future<void> _deleteTable(BuildContext context, WidgetRef ref, PosTable table) async {
    if (!_allowed(ref, 'Delete Table')) return;
    final confirmed = await askConfirm(
      context,
      title: 'حذف طاولة ${table.code}',
      message: 'لا يمكن حذف طاولة عليها طلب جارٍ.',
    );
    if (!confirmed) return;
    await _run(ref, (repo) => repo.deleteTable(table.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(localFloorProvider);
    return data.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(message: 'تعذّر تحميل الصالات: $error'),
      data: (value) => AreasView(
        areas: value.areas,
        tables: value.tables,
        pending: value.pending,
        syncError: value.error,
        onAddArea: () => _editArea(context, ref),
        onEditArea: (area) => _editArea(context, ref, area),
        onDeleteArea: (area) => _deleteArea(context, ref, area),
        onAddTable: () => _editTable(context, ref, value.areas),
        onEditTable: (table) => _editTable(context, ref, value.areas, table),
        onDeleteTable: (table) => _deleteTable(context, ref, table),
      ),
    );
  }
}

class AreasView extends StatelessWidget {
  const AreasView({
    super.key,
    required this.areas,
    required this.tables,
    this.pending = 0,
    this.syncError,
    this.onAddArea,
    this.onEditArea,
    this.onDeleteArea,
    this.onAddTable,
    this.onEditTable,
    this.onDeleteTable,
  });

  final List<Area> areas;
  final List<PosTable> tables;
  final int pending;
  final String? syncError;
  final VoidCallback? onAddArea;
  final ValueChanged<Area>? onEditArea;
  final ValueChanged<Area>? onDeleteArea;
  final VoidCallback? onAddTable;
  final ValueChanged<PosTable>? onEditTable;
  final ValueChanged<PosTable>? onDeleteTable;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final byArea = <int?, List<PosTable>>{};
    for (final table in tables) {
      byArea.putIfAbsent(table.areaId, () => []).add(table);
    }
    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (pending > 0 || syncError != null) ...[
                CardBox(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  child: Row(
                    children: [
                      StatusPill(
                        label: syncError != null ? 'لم تُزامن' : 'بانتظار المزامنة',
                        tone: syncError != null ? PillTone.bad : PillTone.warn,
                        dot: true,
                        height: 22,
                        fontSize: 10.5,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          syncError != null
                              ? 'محفوظة على هذا الجهاز. رفض السيرفر: $syncError'
                              : '$pending تغيير محفوظ على هذا الجهاز ولم يُرفع بعد.',
                          style: T.small.copyWith(color: p.t3),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              CardBox(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text('الصالات', style: T.label.copyWith(color: p.t1)),
                        const SizedBox(width: 8),
                        StatusPill(
                          label: '${areas.length}',
                          tone: PillTone.neutral,
                          height: 22,
                          fontSize: 10.5,
                        ),
                        const Spacer(),
                        if (onAddArea != null)
                          SoftButton(
                            label: 'صالة جديدة',
                            icon: Icons.add,
                            height: 36,
                            fontSize: 13,
                            onTap: onAddArea,
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (areas.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: EmptyState(message: 'لا توجد صالات. أضف صالة قبل إضافة الطاولات.'),
                      ),
                    for (final area in areas)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          border: area == areas.last
                              ? null
                              : Border(bottom: BorderSide(color: p.w06)),
                        ),
                        child: Row(
                          children: [
                            Expanded(child: Text(area.name, style: T.small.copyWith(color: p.t1))),
                            StatusPill(
                              label: '${byArea[area.id]?.length ?? 0} طاولة',
                              tone: PillTone.neutral,
                              height: 21,
                              fontSize: 10,
                            ),
                            if (onEditArea != null)
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: Icon(Icons.edit_outlined, size: 17, color: p.t3),
                                onPressed: () => onEditArea!(area),
                              ),
                            if (onDeleteArea != null)
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: Icon(Icons.delete_outline, size: 17, color: p.t3),
                                onPressed: () => onDeleteArea!(area),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              CardBox(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text('الطاولات', style: T.label.copyWith(color: p.t1)),
                        const SizedBox(width: 8),
                        StatusPill(
                          label: '${tables.length}',
                          tone: PillTone.neutral,
                          height: 22,
                          fontSize: 10.5,
                        ),
                        const Spacer(),
                        if (onAddTable != null)
                          SoftButton(
                            label: 'طاولة جديدة',
                            icon: Icons.add,
                            height: 36,
                            fontSize: 13,
                            onTap: onAddTable,
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (tables.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: EmptyState(message: 'لا توجد طاولات على هذا الفرع.'),
                      ),
                    for (final table in tables)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          border: table == tables.last
                              ? null
                              : Border(bottom: BorderSide(color: p.w06)),
                        ),
                        child: Row(
                          children: [
                            Text(table.code, style: T.small.copyWith(color: p.t1)),
                            const SizedBox(width: 8),
                            Text(
                              '${table.seats} كرسي',
                              style: T.tiny.copyWith(color: p.t5, fontSize: 10.5),
                            ),
                            const Spacer(),
                            if (onEditTable != null)
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: Icon(Icons.edit_outlined, size: 17, color: p.t3),
                                onPressed: () => onEditTable!(table),
                              ),
                            if (onDeleteTable != null)
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: Icon(Icons.delete_outline, size: 17, color: p.t3),
                                onPressed: () => onDeleteTable!(table),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              CardBox(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: p.t4),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'الصالات والطاولات تُعدّل هنا وتُحفظ على الجهاز أولًا. حالة الطاولة اللحظية (مشغولة، مقفولة، طلب جارٍ) تصل من الطلبات وقت المزامنة.',
                        style: T.small.copyWith(color: p.t4, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AreaDialog extends StatefulWidget {
  const _AreaDialog({required this.initial});

  final String initial;

  @override
  State<_AreaDialog> createState() => _AreaDialogState();
}

class _AreaDialogState extends State<_AreaDialog> {
  late final TextEditingController _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('الصالة'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [PosField(label: 'اسم الصالة', controller: _name)],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        TextButton(onPressed: () => Navigator.pop(context, _name.text), child: const Text('حفظ')),
      ],
    );
  }
}

class _TableDialog extends StatefulWidget {
  const _TableDialog({required this.areas, this.table});

  final List<Area> areas;
  final PosTable? table;

  @override
  State<_TableDialog> createState() => _TableDialogState();
}

class _TableDialogState extends State<_TableDialog> {
  late final TextEditingController _code = TextEditingController(text: widget.table?.code ?? '');
  late final TextEditingController _seats =
      TextEditingController(text: '${widget.table?.seats ?? 0}');
  late int? _areaId = widget.table?.areaId;

  @override
  void dispose() {
    _code.dispose();
    _seats.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('الطاولة'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PosField(label: 'كود الطاولة (مثل T2)', controller: _code),
            const SizedBox(height: 10),
            PosField(
              label: 'عدد الكراسي',
              controller: _seats,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<int?>(
              initialValue: _areaId,
              decoration: const InputDecoration(labelText: 'الصالة'),
              items: [
                const DropdownMenuItem<int?>(value: null, child: Text('بلا صالة')),
                for (final area in widget.areas)
                  DropdownMenuItem<int?>(value: area.id, child: Text(area.name)),
              ],
              onChanged: (value) => setState(() => _areaId = value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        TextButton(
          onPressed: () => Navigator.pop(
            context,
            (_code.text, _areaId, int.tryParse(_seats.text.trim()) ?? 0),
          ),
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}
