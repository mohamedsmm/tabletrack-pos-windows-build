import 'package:flutter/material.dart';

import '../../../core/printing/escpos.dart';
import '../../../core/printing/printer_settings.dart';
import '../../../core/printing/receipt.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';

/// The outcome of the last test print, shown under the button.
class PrintResult {
  const PrintResult({required this.ok, required this.message});

  final bool ok;
  final String message;
}

/// Printer setup: paper width, connection, and a test print that proves the
/// whole chain with the same code path a real receipt takes.
class PrinterSettingsView extends StatelessWidget {
  const PrinterSettingsView({
    super.key,
    required this.settings,
    required this.onChanged,
    required this.onTestPrint,
    required this.hostController,
    required this.portController,
    required this.fileController,
    this.printing = false,
    this.result,
    this.printers = const <String>[],
    this.onRefreshPrinters,
    this.title = 'الطابعة',
    this.showPaper = true,
  });

  final PrinterSettings settings;
  final ValueChanged<PrinterSettings> onChanged;
  final VoidCallback onTestPrint;
  final TextEditingController hostController;
  final TextEditingController portController;
  final TextEditingController fileController;
  final bool printing;
  final PrintResult? result;
  final List<String> printers;
  final VoidCallback? onRefreshPrinters;
  final String title;

  // A dashboard printer's paper is set with the printer itself, so its device link hides this choice.
  final bool showPaper;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: 8),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: T.h1.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text(
                    'الورق والاتصال محفوظان على الجهاز، والطباعة تمر على نفس المسار الذي يطبعه الفاتورة.',
                    style: T.small.copyWith(color: p.t4),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            StatusPill(
              label: settings.isConfigured ? settings.summary : 'لم تُضبط',
              tone: settings.isConfigured ? PillTone.good : PillTone.warn,
              dot: true,
            ),
          ],
        ),
        const SizedBox(height: 16),
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showPaper) ...[
                const SectionLabel('عرض الورق'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final paper in PaperWidth.values) ...[
                      Expanded(
                        child: SoftButton(
                          label: paper == PaperWidth.mm58 ? '58 مم · 32 حرف' : '80 مم · 48 حرف',
                          active: settings.paper == paper,
                          onTap: () => onChanged(settings.copyWith(paper: paper)),
                        ),
                      ),
                      if (paper != PaperWidth.values.last) const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
              ],
              const SectionLabel('عدد النسخ'),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final copies in const [1, 2, 3]) ...[
                    Expanded(
                      child: SoftButton(
                        label: '$copies',
                        active: settings.copies == copies,
                        onTap: () => onChanged(settings.copyWith(copies: copies)),
                      ),
                    ),
                    if (copies != 3) const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              const SectionLabel('طريقة الطباعة'),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final mode in PrintMode.values) ...[
                    Expanded(
                      child: SoftButton(
                        label: switch (mode) {
                          PrintMode.raster => 'صورة · تطابق التصميم',
                          PrintMode.text => 'نص · أسرع',
                          PrintMode.driver => 'تعريف ويندوز',
                        },
                        active: settings.mode == mode,
                        onTap: () => onChanged(settings.copyWith(mode: mode)),
                      ),
                    ),
                    if (mode != PrintMode.values.last) const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Text(
                switch (settings.mode) {
                  PrintMode.raster =>
                    'الإيصال يُرسم داخل البرنامج ويُرسل نقاطًا للطابعة، فيخرج بالعربية والتنسيق نفسه على أي طابعة ESC/POS.',
                  PrintMode.text => 'الإيصال يُرسل نصًا بصفحة حروف، أسرع في الإرسال لكنه يعتمد على دعم الطابعة للعربية.',
                  PrintMode.driver =>
                    'للطابعات العادية (حبر أو ليزر) التي لا تفهم أوامر طابعات الإيصالات: يُطبع الإيصال عبر تعريف الطابعة في ويندوز. لا يفتح درج النقود.',
                },
                style: T.tiny.copyWith(color: p.t4),
              ),
              const SizedBox(height: 14),
              const SectionLabel('الاتصال'),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final connection in PrinterConnection.values) ...[
                    Expanded(
                      child: SoftButton(
                        label: switch (connection) {
                          PrinterConnection.network => 'شبكة',
                          PrinterConnection.usb => 'USB',
                          PrinterConnection.file => 'ملف',
                        },
                        active: settings.connection == connection,
                        onTap: () => onChanged(settings.copyWith(connection: connection)),
                      ),
                    ),
                    if (connection != PrinterConnection.values.last)
                      const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              if (settings.connection == PrinterConnection.network) ...[
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: PosField(
                        label: 'عنوان الطابعة',
                        hint: '192.168.1.50',
                        controller: hostController,
                        onChanged: (value) => onChanged(settings.copyWith(host: value.trim())),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: PosField(
                        label: 'المنفذ',
                        hint: '9100',
                        controller: portController,
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          final port = int.tryParse(value.trim());
                          if (port != null && port > 0 && port < 65536) {
                            onChanged(settings.copyWith(port: port));
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'الطابعة الشبكية تستقبل البايتات على المنفذ 9100 مباشرة، بدون تعريف على ويندوز.',
                  style: T.tiny.copyWith(color: p.t4),
                ),
              ] else if (settings.connection == PrinterConnection.usb) ...[
                Row(
                  children: [
                    const Expanded(child: SectionLabel('طابعة ويندوز المثبتة')),
                    GhostButton(
                      label: 'تحديث',
                      icon: Icons.refresh,
                      onTap: onRefreshPrinters,
                      height: 34,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (printers.isEmpty)
                  Text(
                    'لا توجد طابعات مثبتة على هذا الجهاز. ثبّت الطابعة من ويندوز أولًا ثم اضغط تحديث.',
                    style: T.small.copyWith(color: p.t4),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final printer in printers)
                        SoftButton(
                          label: printer,
                          active: settings.queueName == printer,
                          onTap: () => onChanged(settings.copyWith(queueName: printer, name: printer)),
                        ),
                    ],
                  ),
                const SizedBox(height: 10),
                Text(
                  'طباعة USB تمر على Windows spooler ببيانات خام (RAW)، وهي الطريق الوحيد لطابعة USB: لا يوجد مسار شبكة لها.',
                  style: T.tiny.copyWith(color: p.t4),
                ),
              ] else ...[
                PosField(
                  label: 'مسار الملف',
                  hint: 'C:\\pos\\receipt.bin',
                  controller: fileController,
                  onChanged: (value) => onChanged(settings.copyWith(filePath: value.trim())),
                ),
                const SizedBox(height: 8),
                Text(
                  'يكتب البايتات في ملف بدل الطابعة، لفحص الإيصال بدون جهاز.',
                  style: T.tiny.copyWith(color: p.t4),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionLabel('طباعة تجريبية'),
              const SizedBox(height: 6),
              Text(
                'تطبع سطرًا بالعربية والأرقام وبعرض الورق المختار، لتتأكد أن الطابعة تفهم اللغة والتنسيق قبل أول طلب.',
                style: T.small.copyWith(color: p.t4),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: printing ? 'جارٍ الإرسال…' : 'اطبع صفحة اختبار',
                icon: Icons.print_outlined,
                expand: true,
                enabled: !printing && settings.isConfigured,
                onTap: printing ? null : onTestPrint,
              ),
              if (result != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: (result!.ok ? p.good : p.bad).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        result!.ok ? Icons.check_circle_outline : Icons.error_outline,
                        size: 16,
                        color: result!.ok ? p.good : p.bad,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          result!.message,
                          style: T.small.copyWith(
                            color: result!.ok ? p.good : p.bad,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionLabel('صفحة الحروف'),
              const SizedBox(height: 6),
              Text(
                'الإيصال يُرسل بصفحة الحروف ${settings.codePage == EscPosCodePage.cp1256 ? 'CP1256' : 'CP437'} '
                'ويختارها على الطابعة بأمر ESC t. الطابعة التي لا تدعم صفحة عربية تطبع رموزًا بدل الحروف، '
                'وهذا يظهر فورًا في صفحة الاختبار.',
                style: T.small.copyWith(color: p.t4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
