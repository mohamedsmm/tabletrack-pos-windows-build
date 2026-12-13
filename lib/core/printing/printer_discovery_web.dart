import 'printer_discovery.dart';
import 'transports.dart';

Future<List<FoundPrinter>> findPrinters() async => const [];

Future<String> installUsbQueue(FoundPrinter printer) async =>
    throw const PrinterException('ربط الطابعات متاح على جهاز الكاشير فقط.');

Future<String> moveToLocalNetwork(String queue) async =>
    throw const PrinterException('ربط الطابعات متاح على جهاز الكاشير فقط.');

// SUMMARY
// Browser stand-in for the printer search: finds nothing and refuses to set a printer up.
