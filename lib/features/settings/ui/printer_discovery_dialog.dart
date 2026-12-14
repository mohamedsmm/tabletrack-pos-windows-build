import 'package:flutter/material.dart';

import '../../../core/printing/printer_discovery.dart';
import '../../../core/printing/printer_settings.dart';
import '../../../core/printing/receipt.dart';
import '../../../core/printing/transports.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/admin_dialogs.dart';
import '../../../core/ui/widgets.dart';

Future<PrinterSettings?> showPrinterDiscovery(BuildContext context, PrinterSettings current) =>
    showDialog<PrinterSettings>(context: context, builder: (_) => _PrinterDiscoveryDialog(current: current));

class _PrinterDiscoveryDialog extends StatefulWidget {
  const _PrinterDiscoveryDialog({required this.current});

  final PrinterSettings current;

  @override
  State<_PrinterDiscoveryDialog> createState() => _PrinterDiscoveryDialogState();
}

class _PrinterDiscoveryDialogState extends State<_PrinterDiscoveryDialog> {
  List<FoundPrinter>? _found;
  String? _busy;
  String? _error;

  @override
  void initState() {
    super.initState();
    _search();
  }

  Future<void> _search() async {
    setState(() {
      _found = null;
      _error = null;
    });
    final found = await findPrinters();
    if (mounted) setState(() => _found = found);
  }

  Future<void> _run(String step, Future<PrinterSettings> Function() pick) async {
    setState(() {
      _busy = step;
      _error = null;
    });
    try {
      final settings = await pick();
      if (mounted) Navigator.of(context).pop(settings);
    } on PrinterException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  PrinterSettings _overNetwork(String host) =>
      widget.current.copyWith(connection: PrinterConnection.network, host: host, port: 9100, mode: PrintMode.raster);

  void _useNetwork(FoundPrinter printer) => _run('', () async => _overNetwork(printer.host!));

  void _useUsb(FoundPrinter printer) => _run('جارٍ تجهيز الطابعة على ويندوز…', () async {
        final queue = await installUsbQueue(printer);
        return widget.current.copyWith(connection: PrinterConnection.usb, queueName: queue, mode: PrintMode.raster);
      });

  void _moveToNetwork(FoundPrinter printer) => _run('جارٍ نقل الطابعة إلى شبكة المحل… قد يستغرق ذلك 20 ثانية.', () async {
        final queue = await installUsbQueue(printer);
        return _overNetwork(await moveToLocalNetwork(queue));
      });

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return AdminDialog(
      title: 'البحث عن الطابعات',
      width: 520,
      actionLabel: 'ابحث مرة أخرى',
      onAction: _found == null || _busy != null ? null : _search,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?_status(p),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(_error!, style: T.small.copyWith(color: p.bad, height: 1.6)),
            ),
          if (_found != null && _busy == null) ..._results(p, _found!),
        ],
      ),
    );
  }

  Widget? _status(Palette p) {
    final message = _busy ?? (_found == null ? 'جارٍ البحث في منافذ USB وشبكة المحل…' : null);
    if (message == null) return null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center, style: T.small.copyWith(color: p.t3)),
      ]),
    );
  }

  List<Widget> _results(Palette p, List<FoundPrinter> found) {
    if (found.isEmpty) {
      return [
        Text(
          'لم نجد طابعة. تأكد أن الطابعة تعمل، وأن كابل USB أو الشبكة موصول، ثم ابحث مرة أخرى.',
          style: T.small.copyWith(color: p.t3, height: 1.6),
        ),
      ];
    }
    return [
      for (final printer in found)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: CardBox(
            child: Row(children: [
              Icon(printer.isNetwork ? Icons.lan_outlined : Icons.usb, color: p.t2),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(printer.isNetwork ? 'طابعة شبكة' : printer.name, style: T.body.copyWith(color: p.t1)),
                  Text(
                    printer.isNetwork ? printer.host! : 'USB · ${printer.queue ?? 'بدون تعريف، سنجهّزها تلقائيًا'}',
                    textDirection: printer.isNetwork ? TextDirection.ltr : null,
                    style: T.tiny.copyWith(color: p.t4),
                  ),
                ]),
              ),
              if (printer.isNetwork)
                SoftButton(label: 'استخدمها', height: 38, fontSize: 12.5, onTap: () => _useNetwork(printer))
              else ...[
                SoftButton(label: 'USB', height: 38, fontSize: 12.5, onTap: () => _useUsb(printer)),
                const SizedBox(width: 6),
                SoftButton(label: 'انقلها للشبكة', height: 38, fontSize: 12.5, onTap: () => _moveToNetwork(printer)),
              ],
            ]),
          ),
        ),
      Text(
        'انقلها للشبكة: لطابعة Xprinter موصولة بالـ USB وبكابل الشبكة معًا، تأخذ عنوانًا على شبكة المحل لتطبع عليها كل الأجهزة.',
        style: T.tiny.copyWith(color: p.t4, height: 1.6),
      ),
    ];
  }
}

// SUMMARY
// The automatic printer search: lists the USB and network printers it finds and links the chosen one
// to this device, preparing a Windows queue for a driverless USB printer or moving an Xprinter onto
// the shop network over USB, and returns the ready printer settings.
