import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/diag/trace.dart';
import '../../../core/printing/printer_settings.dart';
import '../../../core/printing/receipt.dart';
import '../../../core/printing/transports.dart';
import '../../../core/printing/widget_image.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../../core/money.dart';
import '../../orders/domain/models.dart';
import '../../customers/data/customer_lookup.dart';
import '../../shift/data/shift_repository.dart';
import '../../shift/domain/models.dart';
import '../../printers/data/printers_repository.dart';
import '../../printers/domain/models.dart';
import '../data/local_receipt_settings.dart';
import '../domain/receipt_builder.dart';
import '../domain/receipt_options.dart';
import '../ui/kitchen_ticket_paper.dart';
import '../ui/pickup_slip_paper.dart';
import '../ui/shift_report_paper.dart';
import '../ui/receipt_paper.dart';

// Returns a message the screen can show when something did not come out; printing never throws at the caller.
class PrintController {
  PrintController(this._ref);

  final Ref _ref;

  PrintersRepository get _printers {
    final services = _ref.read(servicesProvider);
    return PrintersRepository(services.api, KvCache(services.db));
  }

  // A printer set up on this device for its own receipts wins over the branch default.
  // Each target carries whether it kicks the drawer; this device's own printer follows the branch default's setting.
  Future<List<(PrinterSettings, bool)>> _receiptPrinters() async {
    final defaults = [
      for (final printer in await _branchPrinters())
        if (printer.isDefault) printer,
    ];
    final local = await PrinterSettingsStore(_ref.read(servicesProvider).secure).load();
    if (local.enabled && local.isConfigured) {
      return [(local, defaults.any((printer) => printer.opensDrawer))];
    }
    return [
      for (final printer in defaults)
        if (await _linked(printer) case final settings?) (settings, printer.opensDrawer),
    ];
  }

  static const _noReceiptPrinter = 'لم تُضبط طابعة الإيصال بعد: الإعدادات ← الطابعات.';

  Future<String?> shiftReport(CashSession session, [Money? counted]) async {
    final targets = await _receiptPrinters();
    if (targets.isEmpty) return _noReceiptPrinter;
    final builder = _builder();
    final (full, movements) = await _shiftDetails(session);
    final app = _ref.read(sessionProvider);
    final printedAt = DateTime.now();
    return _sendAll([
      for (final (settings, _) in targets)
        (
          settings,
          builder.shiftReport(full, counted, settings).withDrawing(
                (width) => renderWidgetImage(
                  ShiftReportPaper(
                    session: full,
                    counted: counted,
                    movements: movements,
                    printedAt: printedAt,
                    width: width.toDouble(),
                    restaurantName: app.restaurantName ?? '',
                    branchName: app.branchName ?? '',
                    deviceName: app.machineAlias ?? '',
                  ),
                  width: width.toDouble(),
                ),
              ),
          false,
        ),
    ]);
  }

  // The report wants the server's full breakdown; offline it prints what the till already holds.
  Future<(CashSession, List<CashMovement>)> _shiftDetails(CashSession session) async {
    if (session.id == 0) return (session, const <CashMovement>[]);
    final services = _ref.read(servicesProvider);
    final repository = ShiftRepository(services.api, services.sync, KvCache(services.db));
    try {
      return (await repository.summary(session.id), await repository.movements(session.id));
    } catch (error) {
      trace('shift report details unavailable: $error');
      return (session, const <CashMovement>[]);
    }
  }

  Future<String?> customerReceipt(PosOrder order) async {
    final targets = await _receiptPrinters();
    if (targets.isEmpty) return _noReceiptPrinter;
    final art = await _artwork(order, withExtras: true);
    final options = art.options;
    final builder = _builder(
      showCustomer: options.shows('show_customer_name'),
      showTable: options.shows('show_table_number'),
      showPayments: options.shows('show_payment_details'),
    );
    final failure = await _sendAll([
      for (final (settings, drawer) in targets)
        (
          settings,
          builder.customerReceipt(order, settings).withDrawing(
                (width) => renderWidgetImage(ReceiptPaper(art: art, width: width.toDouble()), width: width.toDouble()),
              ),
          drawer,
        ),
    ]);

    // The bill is in the customer's hand, so the server learns it was printed: an edit after
    // this print is exactly what the owner's edit-after-print alert looks for.
    if (failure == null) await _recordPrinted(order);

    return failure;
  }

  // Best effort: offline or refused, the receipt is already printed and nothing is undone.
  Future<void> _recordPrinted(PosOrder order) async {
    if (order.id == 0) return;
    try {
      await _ref.read(servicesProvider).api.post('/pos/orders/${order.id}/printed', body: const <String, dynamic>{});
    } catch (error) {
      trace('printed record failed for order ${order.id}: $error');
    }
  }

  // Unpaid takeaway gets only its number to wait with; the full receipt prints when it is paid.
  Future<String?> pickupSlip(PosOrder order) async {
    if (order.orderTypeLabel != 'تيك أواي' || order.isPaid) return null;
    final targets = await _receiptPrinters();
    if (targets.isEmpty) return null;
    final art = await _artwork(order, withExtras: false);
    if (!art.options.pickupStub) return null;
    final builder = _builder();
    return _sendAll([
      for (final (settings, _) in targets)
        (
          settings,
          builder.customerReceipt(order, settings).withDrawing(
                (width) => renderWidgetImage(PickupSlipPaper(art: art, width: width.toDouble()), width: width.toDouble()),
              ),
          false,
        ),
    ]);
  }

  Future<ReceiptArtwork> _artwork(PosOrder order, {required bool withExtras}) async {
    final services = _ref.read(servicesProvider);
    final session = _ref.read(sessionProvider);
    final stored = LocalReceiptSettings(services.db, services.api, branchId: session.branchId ?? 0);
    final options = await stored.forPrinting();
    return ReceiptArtwork(
      order: order,
      options: options,
      printedAt: DateTime.now(),
      restaurantName: session.restaurantName ?? '',
      deviceName: session.machineAlias ?? '',
      logo: options.shows('show_restaurant_logo') ? await _decode(await stored.logo()) : null,
      paymentQr: withExtras && options.qr == ReceiptQr.payment ? await _decode(await stored.paymentQr()) : null,
      visits: withExtras ? await _visits(order) : null,
    );
  }

  // A picture that cannot be read is left off the paper rather than stopping the print.
  Future<ui.Image?> _decode(Uint8List? bytes) async {
    if (bytes == null) return null;
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      return (await codec.getNextFrame()).image;
    } catch (error) {
      trace('receipt picture unreadable: $error');
      return null;
    }
  }

  Future<int?> _visits(PosOrder order) async {
    final phone = (order.customerPhone ?? '').trim();
    if (phone.isEmpty) return null;
    final services = _ref.read(servicesProvider);
    final customer = await findCustomerByPhone(services.api, KvCache(services.db), phone);
    if (customer == null) return null;
    // An order saved offline is not yet counted by the server.
    return customer.ordersCount + (order.isOffline ? 1 : 0);
  }

  Future<String?> kitchenTickets(PosOrder order, List<OrderLine> lines) async {
    final services = _ref.read(servicesProvider);
    final printers = await _branchPrinters();
    trace('print kitchen #${order.orderNumber}: ${lines.length} lines, ${printers.length} printers');
    if (printers.isEmpty) return null;
    final items = await CatalogRepository(services.api, services.db).items();
    final kitchenOf = {for (final item in items) item.id: item.kitchenId};
    final builder = _builder();
    final jobs = <(PrinterSettings, ReceiptDocument, bool)>[];
    final unlinked = <String>[];
    for (final printer in printers) {
      final ticket = [
        for (final line in lines)
          if (_cooks(printer, kitchenOf[line.menuItemId])) line,
      ];
      if (ticket.isEmpty) continue;
      final settings = await _linked(printer);
      if (settings == null) {
        trace('print skipped: ${printer.name} is not linked on this device');
        unlinked.add(printer.name);
        continue;
      }
      final printedAt = DateTime.now();
      jobs.add((
        settings,
        builder.kitchenTicket(order, settings, only: ticket).withDrawing(
              (width) => renderWidgetImage(
                KitchenTicketPaper(order: order, lines: ticket, printedAt: printedAt, width: width.toDouble(), station: printer.name),
                width: width.toDouble(),
              ),
            ),
        false,
      ));
    }
    final failure = await _sendAll(jobs);
    // Without this the ticket is silently lost and the kitchen never sees the order.
    final missing = unlinked.isEmpty
        ? null
        : 'لم تُطبع تذكرة المطبخ على: ${unlinked.join('، ')} — اربطها بهذا الجهاز من الإعدادات ← الطابعات.';
    final messages = [?missing, ?failure];
    return messages.isEmpty ? null : messages.join('\n');
  }

  // An item with no kitchen goes to the default printer, the way the dashboard prints it.
  bool _cooks(BranchPrinter printer, int? kitchenId) =>
      kitchenId == null ? printer.isDefault : printer.kitchenIds.contains(kitchenId);

  Future<List<BranchPrinter>> _branchPrinters() async {
    try {
      return [
        for (final printer in await _printers.printers(cached: true))
          if (printer.isActive && printer.id != null) printer,
      ];
    } catch (error) {
      trace('print printers unreadable: $error');
      return const [];
    }
  }

  Future<PrinterSettings?> _linked(BranchPrinter printer) async {
    final store = PrinterSettingsStore(_ref.read(servicesProvider).secure, printer.id);
    if (!await store.exists()) return null;
    final settings = (await store.load()).copyWith(name: printer.name, paper: printer.paper);
    return settings.enabled && settings.isConfigured ? settings : null;
  }

  ReceiptBuilder _builder({
    bool showCustomer = true,
    bool showTable = true,
    bool showPayments = true,
  }) {
    final session = _ref.read(sessionProvider);
    return ReceiptBuilder(
      restaurantName: session.restaurantName,
      branchName: session.branchName,
      deviceName: session.machineAlias,
      showCustomer: showCustomer,
      showTable: showTable,
      showPayments: showPayments,
    );
  }

  Future<String?> _sendAll(List<(PrinterSettings, ReceiptDocument, bool)> jobs) async {
    final printer = _ref.read(servicesProvider).printer;
    final failures = <String>[];
    for (final (settings, document, drawer) in jobs) {
      try {
        await printer.print(settings, document, openDrawer: drawer);
        final target = settings.toTarget();
        trace('print sent to ${target.name} via ${target.connection.name} ${target.host ?? target.queueName ?? target.filePath ?? ''}');
      } catch (error) {
        final reason = error is PrinterException ? error.message : '$error';
        trace('print failed on ${settings.toTarget().name}: $reason');
        failures.add('${settings.toTarget().name}: $reason');
      }
    }
    if (failures.isEmpty) return null;
    return '${failures.join('\n')}\nستُعاد الطباعة تلقائيًا عند عودة الطابعة.';
  }
}

final printControllerProvider = Provider<PrintController>(PrintController.new);

// SUMMARY
// Sends the customer receipt, kitchen tickets and shift report to the printers the dashboard and this
// device set up. Kitchen tickets are drawn with large quantities and boxed notes, and the shift report with the
// server's full breakdown. The customer receipt is drawn from the receipt settings saved on the device, with the
// logo, payment QR and the customer's visit count, and falls back to plain text on text-mode printers. An
// unpaid takeaway sent to the kitchen gets a small pickup slip with its number when the pickup stub is on.
