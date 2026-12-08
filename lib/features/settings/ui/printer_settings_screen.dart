import 'dart:async';
import '../../../core/api/api_exception.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/printing/printer_settings.dart';
import '../../../core/printing/transports.dart';
import '../../../core/printing/transports_platform.dart';
import '../../../core/ui/widgets.dart';
import '../../receipt/domain/receipt_builder.dart';
import 'printer_settings_view.dart';

/// Loads the printer setup from the device store, saves every change back, and
/// runs the test print through the real printing path.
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
  final _file = TextEditingController();

  PrinterSettings? _settings;
  List<String> _printers = const <String>[];
  PrintResult? _result;
  bool _printing = false;
  Timer? _saveTimer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final services = ref.read(servicesProvider);
    final store = PrinterSettingsStore(services.secure, widget.dashboardPrinterId);
    var settings = widget.initial;
    try {
      if (await store.exists()) settings = await store.load();
    } catch (_) {
      // An unreadable saved setting must not leave the screen spinning; the cashier sets it again.
    }
    if (!mounted) return;
    setState(() {
      _settings = settings;
      _host.text = settings.host;
      _port.text = settings.port.toString();
      _file.text = settings.filePath;
    });
    // Listing Windows printers takes seconds, so the form is shown before it.
    await _refreshPrinters();
  }

  Future<void> _refreshPrinters() async {
    final printers = await listWindowsPrinters();
    if (!mounted) return;
    setState(() => _printers = printers);
  }

  void _change(PrinterSettings settings) {
    setState(() {
      _settings = settings;
      _result = null;
    });
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), () async {
      await PrinterSettingsStore(ref.read(servicesProvider).secure, widget.dashboardPrinterId)
          .save(settings);
      widget.onSaved?.call(settings);
    });
  }

  Future<void> _testPrint() async {
    final settings = _settings;
    if (settings == null) return;
    setState(() {
      _printing = true;
      _result = null;
    });
    try {
      await PrinterSettingsStore(ref.read(servicesProvider).secure, widget.dashboardPrinterId)
          .save(settings);
      await ref
          .read(servicesProvider)
          .printer
          .print(settings, ReceiptBuilder.testPage(settings), retry: false);
      if (!mounted) return;
      setState(() => _result = const PrintResult(ok: true, message: 'تم إرسال صفحة الاختبار إلى الطابعة.'));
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
    _saveTimer?.cancel();
    _host.dispose();
    _port.dispose();
    _file.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    return Panel(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      child: settings == null
          ? const Center(child: CircularProgressIndicator())
          : PrinterSettingsView(
              settings: settings,
              onChanged: _change,
              onTestPrint: _testPrint,
              hostController: _host,
              portController: _port,
              fileController: _file,
              printing: _printing,
              result: _result,
              printers: _printers,
              onRefreshPrinters: _refreshPrinters,
              title: widget.title,
              showPaper: widget.dashboardPrinterId == null,
            ),
    );
  }
}
