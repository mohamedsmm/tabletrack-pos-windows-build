import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/printing/printer_settings.dart';
import '../../../core/printing/receipt.dart';
import '../../../core/printing/transports.dart';
import '../../orders/domain/models.dart';
import '../domain/receipt_builder.dart';

/// Sends the papers to the printer the cashier configured.
///
/// Returns a message the screen can show when nothing came out, and null when
/// the printer took the job. Printing never throws at the caller: a cashier who
/// presses print mid-sale should get a readable line, not a red screen.
class PrintController {
  PrintController(this._ref);

  final Ref _ref;

  Future<String?> customerReceipt(PosOrder order) =>
      _send((builder, settings) => builder.customerReceipt(order, settings));

  Future<String?> kitchenTicket(PosOrder order) =>
      _send((builder, settings) => builder.kitchenTicket(order, settings));

  Future<String?> _send(
    ReceiptDocument Function(ReceiptBuilder builder, PrinterSettings settings) build,
  ) async {
    final services = _ref.read(servicesProvider);
    final settings = await PrinterSettingsStore(services.secure).load();
    if (!settings.enabled) return 'الطباعة متوقفة من إعدادات الطابعة.';
    if (!settings.isConfigured) return 'لم تُضبط الطابعة بعد: الإعدادات ← الطابعة.';

    final session = _ref.read(sessionProvider);
    final builder = ReceiptBuilder(
      restaurantName: session.restaurantName,
      branchName: session.branchName,
      deviceName: session.machineAlias,
    );
    try {
      await services.printer.print(settings, build(builder, settings));
      return null;
    } catch (error) {
      return error is PrinterException ? error.message : 'تعذرت الطباعة: $error';
    }
  }
}

final printControllerProvider = Provider<PrintController>(PrintController.new);
