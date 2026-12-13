import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/printing/printer_settings.dart';
import '../../../core/printing/transports.dart';
import '../../../core/printing/transports_platform.dart';
import '../../receipt/domain/receipt_builder.dart';
import 'printer_discovery_dialog.dart';
import 'printer_settings_view.dart';

class PrinterSettingsPanel extends ConsumerStatefulWidget {
  const PrinterSettingsPanel({
    super.key,
    this.dashboardPrinterId,
    this.title = 'طابعة الكاشير',
    this.initial = const PrinterSettings(),
    this.onSaved,
  });

  final int? dashboardPrinterId;
  final String title;

  // Used when this device has not linked the printer yet, so the paper starts as the dashboard set it.
  final PrinterSettings initial;
  final ValueChanged<PrinterSettings>? onSaved;

  @override
  ConsumerState<PrinterSettingsPanel> createState() => _PrinterSettingsPanelState();
}

class _PrinterSettingsPanelState extends ConsumerState<PrinterSettingsPanel> {
  final _host = TextEditingController();
  final _port = TextEditingController();

  PrinterSettings? _settings;
  PrinterSettings? _stored;
  List<String> _printers = const <String>[];
  PrintResult? _result;
  bool _printing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final services = ref.read(servicesProvider);
    final store = PrinterSettingsStore(services.secure, widget.dashboardPrinterId);
    var settings = widget.initial;
    var linked = false;
    try {
      linked = await store.exists();
      if (linked) settings = await store.load();
    } catch (_) {
      // An unreadable saved setting must not leave the screen spinning; the cashier sets it again.
    }
    if (!mounted) return;
    setState(() {
      _settings = settings;
      // Nothing saved yet counts as unsaved, so the save button is live from the start.
      _stored = linked ? settings : null;
      _host.text = settings.host;
      _port.text = settings.port.toString();
    });
    // Listing Windows printers takes seconds, so the form is shown before it.
    await _refreshPrinters();
  }

  Future<void> _refreshPrinters() async {
    final printers = await listWindowsPrinters();
    if (!mounted) return;
    setState(() => _printers = printers);
  }

  Future<void> _discover() async {
    final current = _settings;
    if (current == null) return;
    final found = await showPrinterDiscovery(context, current);
    if (found == null || !mounted) return;
    _host.text = found.host;
    _port.text = found.port.toString();
    _change(found);
    await _refreshPrinters();
    await _testPrint();
  }

  void _change(PrinterSettings settings) => setState(() {
        _settings = settings;
        _result = null;
      });

  Future<void> _save() async {
    final settings = _settings;
    if (settings == null) return;
    setState(() => _saving = true);
    await PrinterSettingsStore(ref.read(servicesProvider).secure, widget.dashboardPrinterId).save(settings);
    widget.onSaved?.call(settings);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _stored = settings;
      _result = const PrintResult(ok: true, message: 'تم حفظ إعدادات الطابعة على هذا الجهاز.');
    });
  }

  Future<void> _testPrint() async {
    final settings = _settings;
    if (settings == null) return;
    await _save();
    if (!mounted) return;
    setState(() {
      _printing = true;
      _result = null;
    });
    try {
      await ref
          .read(servicesProvider)
          .printer
          .print(settings, ReceiptBuilder.testPage(settings), retry: false);
      if (!mounted) return;
      setState(() => _result = const PrintResult(
            ok: true,
            message: 'تم إرسال صفحة الاختبار إلى الطابعة. إن خرجت الورقة فارغة فاقلب رول الورق: الوجه الحراري يكون للأعلى.',
          ));
    } catch (error) {
      if (!mounted) return;
      setState(() => _result = PrintResult(
            ok: false,
            message: error is PrinterException ? error.message : 'تعذرت الطباعة. ${cashierMessage(error)}',
          ));
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  @override
  void dispose() {
    _host.dispose();
    _port.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    if (settings == null) {
      return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
    }
    return PrinterSettingsView(
              settings: settings,
              onChanged: _change,
              onSave: _save,
              onTestPrint: _testPrint,
              hostController: _host,
              portController: _port,
              dirty: _stored == null || _stored!.toJson().toString() != settings.toJson().toString(),
              saving: _saving,
              printing: _printing,
              result: _result,
              printers: _printers,
              onRefreshPrinters: _refreshPrinters,
              onDiscover: _discover,
              title: widget.title,
              showPaper: widget.dashboardPrinterId == null,
            );
  }
}

// SUMMARY
// Device link panel for one printer: loads its saved setup from this device, keeps edits until
// the cashier presses save, links a printer found by the automatic search and test-prints it at once,
// and runs the test print through the real printing path.
