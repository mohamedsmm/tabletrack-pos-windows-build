import '../../../core/money.dart';
import '../../../core/printing/printer_settings.dart';
import '../../../core/printing/receipt.dart';
import '../../orders/domain/models.dart';

/// Turns a real order into the papers the printer receives.
///
/// Nothing here is a placeholder: every line comes from the order the cashier
/// is looking at, and the paper width decides the column count.
class ReceiptBuilder {
  const ReceiptBuilder({
    this.restaurantName,
    this.branchName,
    this.taxNumber,
    this.deviceName,
    this.showCustomer = true,
    this.showTable = true,
    this.showPayments = true,
  });

  final String? restaurantName;
  final String? branchName;
  final String? taxNumber;
  final String? deviceName;
  final bool showCustomer;
  final bool showTable;
  final bool showPayments;

  ReceiptDocument customerReceipt(PosOrder order, PrinterSettings settings) {
    final width = settings.paper.columns;
    String row(String label, String amount) =>
        ReceiptDocument.padRow(label, amount, width: width);

    final lines = <ReceiptLine>[
      if (branchName != null && branchName!.isNotEmpty)
        ReceiptLine(branchName!, align: ReceiptAlign.center),
      if (taxNumber != null && taxNumber!.isNotEmpty)
        ReceiptLine('الرقم الضريبي $taxNumber', align: ReceiptAlign.center),
      const ReceiptLine(''),
      const ReceiptLine('فاتورة ضريبية مبسطة', bold: true, align: ReceiptAlign.center),
      ReceiptLine.dividerLine,
      ReceiptLine(row('رقم الطلب', '#${order.orderNumber}')),
      ReceiptLine(row('النوع', _orderType(order))),
      if (showTable && (order.tableName ?? '').isNotEmpty)
        ReceiptLine(row('الطاولة', order.tableName!)),
      if ((order.cashierName ?? '').isNotEmpty)
        ReceiptLine(row('الكاشير', order.cashierName!)),
      if (order.createdAt != null) ReceiptLine(row('التاريخ', _stamp(order.createdAt!))),
      if (showCustomer && (order.customerName ?? '').isNotEmpty)
        ReceiptLine(row('العميل', order.customerName!)),
      ReceiptLine.dividerLine,
      ReceiptLine(
        ReceiptDocument.padColumns(<String>['الصنف', 'ك', 'المبلغ'], width: width),
        bold: true,
      ),
      for (final item in order.items)
        ReceiptLine(
          ReceiptDocument.padColumns(
            <String>[_shortName(item.name, width), '${item.quantity}', _amount(item.total)],
            width: width,
          ),
        ),
      if (order.items.isEmpty)
        ReceiptLine(row('لا توجد أصناف مسجلة', '')),
      ReceiptLine.dividerLine,
      ReceiptLine(row('الإجمالي', _amount(order.total)), bold: true),
      if (showPayments)
        for (final payment in order.payments)
          ReceiptLine(row(payment.methodLabel, _amount(payment.amount))),
      if (order.amountPaid > Money.zero)
        ReceiptLine(row('المدفوع', _amount(order.amountPaid))),
      if (order.balance > Money.zero)
        ReceiptLine(row('المتبقي', _amount(order.balance)), bold: true),
      const ReceiptLine(''),
      const ReceiptLine('شكرًا لزيارتكم', align: ReceiptAlign.center),
      ReceiptLine(
        [
          if ((deviceName ?? '').isNotEmpty) deviceName!,
          if (order.isOffline) 'طبع بدون إنترنت',
        ].join(' · '),
        align: ReceiptAlign.center,
      ),
    ];

    return ReceiptDocument(
      title: (restaurantName ?? '').isEmpty ? 'فاتورة' : restaurantName!,
      lines: lines,
      paper: settings.paper,
      codePage: settings.codePage,
    );
  }

  /// A kitchen ticket: only what the kitchen needs, and the note under each
  /// item, because the kitchen reads it while cooking.
  ReceiptDocument kitchenTicket(
    PosOrder order,
    PrinterSettings settings, {
    List<OrderLine>? only,
  }) {
    final lines = <ReceiptLine>[
      if ((order.tableName ?? '').isEmpty)
        const ReceiptLine('طلب', bold: true, align: ReceiptAlign.center)
      else
        ReceiptLine(order.tableName!, bold: true, align: ReceiptAlign.center),
      ReceiptLine('طلب #${order.orderNumber} · ${_orderType(order)}',
          align: ReceiptAlign.center),
      if ((order.cashierName ?? '').isNotEmpty)
        ReceiptLine(order.cashierName!, align: ReceiptAlign.center),
      ReceiptLine.dividerLine,
      for (final item in only ?? order.items) ...[
        ReceiptLine('${item.quantity}× ${item.name}', bold: true, align: ReceiptAlign.center),
        if ((item.variationName ?? '').isNotEmpty)
          ReceiptLine(item.variationName!, align: ReceiptAlign.center),
        if ((item.note ?? '').isNotEmpty)
          ReceiptLine(item.note!, align: ReceiptAlign.center),
        for (final modifier in item.modifiers)
          ReceiptLine(modifier, align: ReceiptAlign.center),
      ],
      ReceiptLine.dividerLine,
      ReceiptLine(
        '${_stamp(DateTime.now())} · ${deviceName ?? ''}',
        align: ReceiptAlign.center,
      ),
    ];
    return ReceiptDocument(
      title: 'تذكرة مطبخ',
      lines: lines,
      paper: settings.paper,
      codePage: settings.codePage,
    );
  }

  /// What the test print button sends: the paper width, the code page and the
  /// Arabic shaping all show up on the paper, so a wrong setting is visible at
  /// once instead of on the first real order.
  static ReceiptDocument testPage(PrinterSettings settings) {
    final width = settings.paper.columns;
    String row(String label, String amount) =>
        ReceiptDocument.padRow(label, amount, width: width);
    return ReceiptDocument(
      title: 'طباعة تجريبية',
      paper: settings.paper,
      codePage: settings.codePage,
      lines: <ReceiptLine>[
        ReceiptLine('عرض الورق ${settings.paper == PaperWidth.mm58 ? 58 : 80} مم',
            align: ReceiptAlign.center),
        ReceiptLine('عدد الحروف في السطر $width', align: ReceiptAlign.center),
        ReceiptLine('الاتصال ${settings.connection.label}', align: ReceiptAlign.center),
        ReceiptLine.dividerLine,
        ReceiptLine('١٢٣٤٥٦٧٨٩٠ 1234567890', align: ReceiptAlign.center),
        ReceiptLine('ابتثجحخدذرزسشصضطظعغفقكلمنهوي', align: ReceiptAlign.center),
        ReceiptLine('مشويات مشكل · كفتة · شيش طاووق', align: ReceiptAlign.center),
        ReceiptLine.dividerLine,
        ReceiptLine(row('الصنف', 'المبلغ'), bold: true),
        ReceiptLine(row('كفتة مشوية', '320.00')),
        ReceiptLine(row('ريش ضاني', '390.00')),
        ReceiptLine.dividerLine,
        ReceiptLine('إذا ظهر هذا السطر متصلًا ومقروءًا فالطابعة تدعم العربية.',
            align: ReceiptAlign.center),
        ReceiptLine('${_stamp(DateTime.now())} · ${settings.summary}',
            align: ReceiptAlign.center),
      ],
    );
  }

  static String _shortName(String name, int width) {
    final limit = width - 16;
    if (name.length <= limit) return name;
    return '${name.substring(0, limit)}…';
  }

  static String _amount(Money value) => value.format(grouping: false);

  static String _orderType(PosOrder order) {
    final type = (order.orderTypeName ?? '').trim();
    final table = (order.tableName ?? '').trim();
    if (table.isEmpty) return type;
    if (type.isEmpty) return table;
    return '$type · $table';
  }

  static String _stamp(DateTime value) {
    String two(int number) => number.toString().padLeft(2, '0');
    return '${two(value.day)}/${two(value.month)}/${value.year} '
        '${two(value.hour)}:${two(value.minute)}';
  }
}
