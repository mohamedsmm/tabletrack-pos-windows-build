import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/printing/printer_settings.dart';
import '../../../core/printing/receipt.dart';
import '../../../core/services.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/admin_dialogs.dart';
import '../../../core/ui/widgets.dart';
import '../../settings/ui/printer_settings_screen.dart';
import '../data/printers_repository.dart';
import '../domain/models.dart';

typedef PrintersSetup = ({List<BranchPrinter> printers, List<Kitchen> kitchens, Set<int> linked});

PrintersRepository _repository(Services services) =>
    PrintersRepository(services.api, KvCache(services.db));

final printersSetupProvider = FutureProvider.autoDispose<PrintersSetup>((ref) async {
  final repository = _repository(ref.read(servicesProvider));
  final printers = await repository.printers();
  final secure = ref.read(servicesProvider).secure;
  final linked = <int>{};
  for (final printer in printers) {
    final id = printer.id;
    if (id == null) continue;
    try {
      if (await PrinterSettingsStore(secure, id).exists()) linked.add(id);
    } catch (_) {
      // Unreadable local link: shown as not linked rather than failing the whole list.
    }
  }
  return (printers: printers, kitchens: await repository.kitchens(), linked: linked);
});

class PrintersScreen extends ConsumerStatefulWidget {
  const PrintersScreen({super.key});

  @override
  ConsumerState<PrintersScreen> createState() => _PrintersScreenState();
}

class _PrintersScreenState extends ConsumerState<PrintersScreen> {
  // null is this device's own receipt printer; a printer without an id is a new one being added.
  BranchPrinter? _selected;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final setup = ref.watch(printersSetupProvider);
    final canManage = ref.watch(sessionProvider).can('Manage Settings');
    final data = setup.value;
    return Row(
      children: [
        SizedBox(
          width: 320,
          child: Panel(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text('الطابعات', style: T.h1.copyWith(color: p.t1)),
                    const Spacer(),
                    if (canManage)
                      SoftButton(
                        label: 'طابعة جديدة',
                        icon: Icons.add,
                        height: 38,
                        fontSize: 12,
                        onTap: () => setState(() => _selected = const BranchPrinter()),
                      ),
                  ],
                ),
                if (!canManage)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('إضافة الطابعات وتعديلها تحتاج حساب المدير.',
                        style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
                  ),
                const SizedBox(height: 10),
                _PrinterTile(
                  title: 'طابعة إيصالات هذا الجهاز',
                  subtitle: 'اختيارية: تطبع إيصال العميل بدل الطابعة الافتراضية',
                  active: _selected == null,
                  onTap: () => setState(() => _selected = null),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: setup.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (error, _) => EmptyState(message: 'تعذّر تحميل الطابعات: ${cashierMessage(error)}'),
                    data: (data) => ListView(
                      children: [
                        for (final printer in data.printers)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: _PrinterTile(
                              title: printer.name,
                              subtitle: [
                                if (printer.isDefault) 'الافتراضية',
                                _kitchenNames(printer, data.kitchens),
                                data.linked.contains(printer.id) ? 'مربوطة بهذا الجهاز' : 'غير مربوطة هنا',
                              ].where((part) => part.isNotEmpty).join(' · '),
                              active: _selected?.id == printer.id,
                              muted: !printer.isActive,
                              onTap: () => setState(() => _selected = printer),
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
        const SizedBox(width: 12),
        Expanded(child: _detail(data, canManage)),
      ],
    );
  }

  Widget _detail(PrintersSetup? data, bool canManage) {
    final printer = _selected;
    if (printer == null) {
      return _scrolling(const PrinterSettingsPanel(title: 'طابعة إيصالات هذا الجهاز'));
    }
    final form = _BranchPrinterForm(
      key: ValueKey(printer.id ?? 'new'),
      printer: printer,
      kitchens: data?.kitchens ?? const [],
      canManage: canManage,
      onSaved: () {
        ref.invalidate(printersSetupProvider);
        if (printer.id == null) setState(() => _selected = null);
      },
      onDeleted: () {
        ref.invalidate(printersSetupProvider);
        setState(() => _selected = null);
      },
    );
    if (printer.id == null) return _scrolling(form);
    // The link to this device comes first: it is what makes the paper come out here.
    return _scrolling(Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrinterSettingsPanel(
          key: ValueKey('link-${printer.id}'),
          dashboardPrinterId: printer.id,
          title: 'ربط ${printer.name} بهذا الجهاز',
          initial: PrinterSettings(name: printer.name, paper: printer.paper),
          onSaved: (_) => ref.invalidate(printersSetupProvider),
        ),
        const Padding(padding: EdgeInsets.symmetric(vertical: 18), child: Divider(height: 1)),
        form,
      ],
    ));
  }

  Widget _scrolling(Widget child) => Panel(
        padding: EdgeInsets.zero,
        child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(18, 16, 18, 16), child: child),
      );

  String _kitchenNames(BranchPrinter printer, List<Kitchen> kitchens) => [
        for (final kitchen in kitchens)
          if (printer.kitchenIds.contains(kitchen.id)) kitchen.name,
      ].join('، ');
}

class _PrinterTile extends StatelessWidget {
  const _PrinterTile({
    required this.title,
    required this.subtitle,
    required this.active,
    required this.onTap,
    this.muted = false,
  });

  final String title;
  final String subtitle;
  final bool active;
  final bool muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tappable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: active ? p.w05 : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(Icons.print_outlined, size: 18, color: muted ? p.t5 : p.t3),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: T.small.copyWith(color: muted ? p.t4 : p.t1)),
                  Text(subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BranchPrinterForm extends ConsumerStatefulWidget {
  const _BranchPrinterForm({
    super.key,
    required this.printer,
    required this.kitchens,
    required this.canManage,
    required this.onSaved,
    required this.onDeleted,
  });

  final BranchPrinter printer;
  final List<Kitchen> kitchens;
  final bool canManage;
  final VoidCallback onSaved;
  final VoidCallback onDeleted;

  @override
  ConsumerState<_BranchPrinterForm> createState() => _BranchPrinterFormState();
}

class _BranchPrinterFormState extends ConsumerState<_BranchPrinterForm> {
  late BranchPrinter _printer = widget.printer;
  late final _name = TextEditingController(text: widget.printer.name);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _run(
    Future<void> Function(PrintersRepository repository) call,
    String done,
    VoidCallback after,
  ) async {
    final notice = ref.read(noticeProvider.notifier);
    setState(() => _saving = true);
    try {
      await call(_repository(ref.read(servicesProvider)));
      notice.show(done, isSuccess: true);
      if (!mounted) return;
      setState(() => _saving = false);
      after();
    } on ApiException catch (error) {
      notice.show(_refusal(error), isError: true);
      if (mounted) setState(() => _saving = false);
    }
  }

  // The server answers these rules in English; the cashier needs what to do next.
  String _refusal(ApiException error) {
    final message = error.message;
    final taken = RegExp(r'already assigned to another printer: (.+?)\.?$').firstMatch(message);
    if (taken != null) {
      return 'المطبخ «${taken.group(1)}» مربوط بطابعة أخرى. افصله عنها أولًا أو اختر مطبخًا آخر.';
    }
    final defaultOne = RegExp(r'already has a default printer: (.+?) \(id').firstMatch(message);
    if (defaultOne != null) {
      return 'الطابعة «${defaultOne.group(1)}» هي الافتراضية للفرع. ألغِ الافتراضية منها أولًا.';
    }
    if (error.statusCode == 403) {
      return 'حسابك لا يملك صلاحية إدارة الطابعات. سجّل الدخول بحساب المدير.';
    }
    return error.displayMessage;
  }

  Future<void> _delete() async {
    final confirmed = await askConfirm(
      context,
      title: 'حذف ${_printer.name}',
      message: 'ستُحذف الطابعة من كل أجهزة الفرع ومن لوحة التحكم.',
    );
    if (!confirmed) return;
    await _run((repository) => repository.delete(_printer.id!), 'تم حذف الطابعة.', widget.onDeleted);
  }

  void _toggleKitchen(int id) {
    final ids = [..._printer.kitchenIds];
    ids.contains(id) ? ids.remove(id) : ids.add(id);
    setState(() => _printer = _printer.copyWith(kitchenIds: ids));
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final editable = widget.canManage && !_saving;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _printer.id == null ? 'طابعة جديدة للفرع' : 'إعدادات الطابعة في لوحة التحكم',
          style: T.h3.copyWith(color: p.t1),
        ),
        const SizedBox(height: 4),
        Text(
          'هذه الإعدادات مشتركة مع لوحة التحكم وكل أجهزة الفرع.',
          style: T.tiny.copyWith(color: p.t4, fontSize: 11),
        ),
        const SizedBox(height: 10),
        PosField(
          label: 'اسم الطابعة',
          controller: _name,
          height: 46,
          enabled: editable,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final paper in PaperWidth.values) ...[
              Expanded(
                child: SoftButton(
                  label: paper == PaperWidth.mm58 ? 'ورق 58 مم' : 'ورق 80 مم',
                  height: 38,
                  active: _printer.paper == paper,
                  onTap: editable ? () => setState(() => _printer = _printer.copyWith(paper: paper)) : null,
                ),
              ),
              if (paper != PaperWidth.values.last) const SizedBox(width: 8),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Text('المطابخ التي تطبع عليها', style: T.small.copyWith(color: p.t4)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final kitchen in widget.kitchens)
              SoftButton(
                // The server refuses a kitchen another printer already prints for.
                label: kitchen.printerId != null && kitchen.printerId != _printer.id
                    ? '${kitchen.name} · على طابعة أخرى'
                    : kitchen.name,
                height: 34,
                fontSize: 12,
                active: _printer.kitchenIds.contains(kitchen.id),
                onTap: editable ? () => _toggleKitchen(kitchen.id) : null,
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: Text('الطابعة الافتراضية (الإيصال والأصناف بدون مطبخ)', style: T.small.copyWith(color: p.t2))),
            PosSwitch(
              value: _printer.isDefault,
              onChanged: editable ? (value) => setState(() => _printer = _printer.copyWith(isDefault: value)) : null,
            ),
          ],
        ),
        Row(
          children: [
            Expanded(child: Text('فتح درج النقدية مع إيصال العميل', style: T.small.copyWith(color: p.t2))),
            PosSwitch(
              value: _printer.opensDrawer,
              onChanged: editable ? (value) => setState(() => _printer = _printer.copyWith(opensDrawer: value)) : null,
            ),
          ],
        ),
        Row(
          children: [
            Expanded(child: Text('مفعّلة', style: T.small.copyWith(color: p.t2))),
            PosSwitch(
              value: _printer.isActive,
              onChanged: editable ? (value) => setState(() => _printer = _printer.copyWith(isActive: value)) : null,
            ),
          ],
        ),
        if (widget.canManage) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              if (_printer.id != null) ...[
                SizedBox(width: 96, child: GhostButton(label: 'حذف', height: 44, onTap: editable ? _delete : null)),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: PrimaryButton(
                  label: _saving ? 'جارٍ الحفظ…' : 'حفظ',
                  height: 44,
                  onTap: editable && _name.text.trim().isNotEmpty
                      ? () => _run(
                            (repository) => repository.save(_printer.copyWith(name: _name.text.trim())),
                            'تم حفظ الطابعة.',
                            widget.onSaved,
                          )
                      : null,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

// SUMMARY
// Printers page: lists this device's receipt printer and the branch printers
// from the dashboard, adds, edits and deletes branch printers (name, paper,
// kitchens, default, active), and links each one to this device by IP or USB.
