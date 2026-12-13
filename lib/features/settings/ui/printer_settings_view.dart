import 'package:flutter/material.dart';

import '../../../core/printing/printer_settings.dart';
import '../../../core/printing/receipt.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';

class PrintResult {
  const PrintResult({required this.ok, required this.message});

  final bool ok;
  final String message;
}

class PrinterSettingsView extends StatelessWidget {
  const PrinterSettingsView({
    super.key,
    required this.settings,
    required this.onChanged,
    required this.onSave,
    required this.onTestPrint,
    required this.hostController,
    required this.portController,
    this.dirty = false,
    this.saving = false,
    this.printing = false,
    this.result,
    this.printers = const <String>[],
    this.onRefreshPrinters,
    this.onDiscover,
    this.title = 'الطابعة',
    this.showPaper = true,
  });

  final PrinterSettings settings;
  final ValueChanged<PrinterSettings> onChanged;
  final VoidCallback onSave;
  final VoidCallback onTestPrint;
  final TextEditingController hostController;
  final TextEditingController portController;
  final bool dirty;
  final bool saving;
  final bool printing;
  final PrintResult? result;
  final List<String> printers;
  final VoidCallback? onRefreshPrinters;
  final VoidCallback? onDiscover;
  final String title;

  // A dashboard printer's paper is set with the printer itself, so its device link hides this choice.
  final bool showPaper;

  bool get _office => settings.mode == PrintMode.driver;

  void _pickKind(bool office) {
    if (office) {
      onChanged(settings.copyWith(mode: PrintMode.driver, connection: PrinterConnection.usb));
      return;
    }
    onChanged(settings.copyWith(
      mode: PrintMode.raster,
      // Writing to a file was a bench tool; a thermal printer is reached by network or USB.
      connection: settings.connection == PrinterConnection.file ? PrinterConnection.network : settings.connection,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: T.h2.copyWith(color: p.t1))),
            StatusPill(
              label: settings.isConfigured ? settings.summary : 'غير مربوطة بهذا الجهاز',
              tone: settings.isConfigured ? PillTone.good : PillTone.warn,
              dot: true,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text('يُحفظ على هذا الجهاز فقط، ويعمل بدون إنترنت.', style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
        const SizedBox(height: 16),
        if (onDiscover != null && !_office) ...[
          PrimaryButton(label: 'ابحث عن الطابعات واربطها تلقائيًا', icon: Icons.search, height: 48, fontSize: 14, onTap: onDiscover),
          const SizedBox(height: 6),
          Text('أو اضبطها يدويًا من الخطوات التالية.', textAlign: TextAlign.center, style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
          const SizedBox(height: 12),
        ],
        _Step(
          number: 1,
          title: 'نوع الطابعة',
          child: Row(
            children: [
              Expanded(
                child: _Choice(
                  icon: Icons.receipt_long_outlined,
                  title: 'طابعة إيصالات',
                  subtitle: 'حرارية مثل XP-80',
                  active: !_office,
                  onTap: () => _pickKind(false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Choice(
                  icon: Icons.print_outlined,
                  title: 'طابعة عادية',
                  subtitle: 'حبر أو ليزر مثل Canon',
                  active: _office,
                  onTap: () => _pickKind(true),
                ),
              ),
            ],
          ),
        ),
        if (!_office)
          _Step(
            number: 2,
            title: 'طريقة التوصيل',
            child: Row(
              children: [
                for (final connection in const [PrinterConnection.usb, PrinterConnection.network]) ...[
                  Expanded(
                    child: SoftButton(
                      label: connection == PrinterConnection.usb ? 'USB · مثبتة على ويندوز' : 'شبكة · عنوان IP',
                      height: 44,
                      active: settings.connection == connection,
                      onTap: () => onChanged(settings.copyWith(connection: connection)),
                    ),
                  ),
                  if (connection == PrinterConnection.usb) const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        _Step(
          number: _office ? 2 : 3,
          title: settings.connection == PrinterConnection.network ? 'عنوان الطابعة' : 'اختر الطابعة',
          trailing: settings.connection == PrinterConnection.network
              ? null
              : GhostButton(label: 'تحديث', icon: Icons.refresh, height: 32, onTap: onRefreshPrinters),
          child: settings.connection == PrinterConnection.network ? _networkFields() : _installedPrinters(p),
        ),
        _Step(
          number: _office ? 3 : 4,
          title: showPaper ? 'الورق والنسخ' : 'عدد النسخ',
          child: Row(
            children: [
              if (showPaper) ...[
                for (final paper in PaperWidth.values) ...[
                  Expanded(
                    child: SoftButton(
                      label: paper == PaperWidth.mm58 ? '58 مم' : '80 مم',
                      height: 40,
                      active: settings.paper == paper,
                      onTap: () => onChanged(settings.copyWith(paper: paper)),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                const SizedBox(width: 8),
              ],
              for (final copies in const [1, 2, 3]) ...[
                Expanded(
                  child: SoftButton(
                    label: copies == 1 ? 'نسخة' : '$copies نسخ',
                    height: 40,
                    active: settings.copies == copies,
                    onTap: () => onChanged(settings.copyWith(copies: copies)),
                  ),
                ),
                if (copies != 3) const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        if (!_office)
          Row(
            children: [
              Expanded(
                child: Text(
                  'طباعة نصية أسرع (للطابعات التي تدعم العربية فقط)',
                  style: T.small.copyWith(color: p.t3),
                ),
              ),
              PosSwitch(
                value: settings.mode == PrintMode.text,
                onChanged: (text) => onChanged(settings.copyWith(mode: text ? PrintMode.text : PrintMode.raster)),
              ),
            ],
          ),
        if (_office)
          Text('الطابعة العادية لا تفتح درج النقود.', style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: PrimaryButton(
                label: saving ? 'جارٍ الحفظ…' : dirty ? 'حفظ' : 'محفوظ',
                icon: dirty ? Icons.save_outlined : Icons.check,
                height: 46,
                enabled: dirty && !saving && settings.isConfigured,
                onTap: onSave,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SoftButton(
                label: printing ? 'جارٍ الإرسال…' : 'حفظ وطباعة تجربة',
                icon: Icons.print_outlined,
                height: 46,
                onTap: printing || !settings.isConfigured ? null : onTestPrint,
              ),
            ),
          ],
        ),
        if (!settings.isConfigured) ...[
          const SizedBox(height: 8),
          Text(
            settings.connection == PrinterConnection.network ? 'أدخل عنوان الطابعة أولًا.' : 'اختر الطابعة من القائمة أولًا.',
            style: T.tiny.copyWith(color: Palette.accent, fontSize: 11.5),
          ),
        ],
        if (result case final result?) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: (result.ok ? p.good : p.bad).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(result.ok ? Icons.check_circle_outline : Icons.error_outline,
                    size: 16, color: result.ok ? p.good : p.bad),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(result.message,
                      style: T.small.copyWith(color: result.ok ? p.good : p.bad, fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _networkFields() => Row(
        children: [
          Expanded(
            flex: 3,
            child: PosField(
              label: 'عنوان IP',
              hint: '192.168.1.50',
              controller: hostController,
              latin: true,
              height: 48,
              onChanged: (value) => onChanged(settings.copyWith(host: value.trim())),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: PosField(
              label: 'المنفذ',
              hint: '9100',
              controller: portController,
              latin: true,
              height: 48,
              keyboardType: TextInputType.number,
              onChanged: (value) {
                final port = int.tryParse(value.trim());
                if (port != null && port > 0 && port < 65536) onChanged(settings.copyWith(port: port));
              },
            ),
          ),
        ],
      );

  Widget _installedPrinters(Palette p) {
    if (printers.isEmpty) {
      return Text(
        'لا توجد طابعات مثبتة على ويندوز. ثبّت تعريف الطابعة ثم اضغط تحديث.',
        style: T.small.copyWith(color: p.t4),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final printer in printers)
          SoftButton(
            label: printer,
            icon: Icons.print_outlined,
            height: 40,
            active: settings.queueName == printer,
            onTap: () => onChanged(settings.copyWith(queueName: printer)),
          ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.title, required this.child, this.trailing});

  final int number;
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 11,
                backgroundColor: p.w05,
                child: Text('$number', style: T.tiny.copyWith(color: p.t2, fontSize: 11)),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: T.small.copyWith(color: p.t2, fontWeight: FontWeight.w600))),
              ?trailing,
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return CardBox(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      color: active ? p.w05 : null,
      child: Row(
        children: [
          Icon(icon, size: 22, color: active ? p.t1 : p.t4),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: T.small.copyWith(color: p.t1, fontWeight: FontWeight.w600)),
                Text(subtitle, style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
              ],
            ),
          ),
          if (active) Icon(Icons.check_circle, size: 18, color: p.good),
        ],
      ),
    );
  }
}

// SUMMARY
// Device link for one printer, laid out as steps: an automatic search first, then printer kind
// (receipt or office), how it is connected, which printer or address, paper and copies, then an
// explicit save and a test print.
