import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../json.dart';
import 'printer_discovery.dart';
import 'transports.dart';
import 'windows_raw_printer.dart';

const _rawPort = 9100;
const _genericDriver = 'Generic / Text Only';

Future<List<FoundPrinter>> findPrinters() async {
  final results = await Future.wait([_usbPrinters(), _networkPrinters()]);
  return [...results[0], ...results[1]];
}

// A USB printer shows up as a USBPRINT device whose instance id ends with its port, such as USB005.
const _usbScript = r'''
$queues = @{}; Get-Printer | ForEach-Object { $queues[$_.PortName] = $_.Name }
$found = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like 'USBPRINT\*' } | ForEach-Object {
  $port = ($_.InstanceId -split '&')[-1]
  [pscustomobject]@{ name = $_.FriendlyName; port = $port; queue = $queues[$port] }
})
ConvertTo-Json -InputObject $found -Compress
''';

Future<List<FoundPrinter>> _usbPrinters() async {
  if (!Platform.isWindows) return const [];
  final output = await _powershell(_usbScript);
  if (output == null || output.isEmpty) return const [];
  final decoded = jsonDecode(output);
  return [
    for (final entry in decoded is List ? decoded : [decoded])
      if (asString(asMap(entry)['port']) case final port?)
        FoundPrinter.usb(
          name: asString(asMap(entry)['name']) ?? port,
          usbPort: port,
          queue: asString(asMap(entry)['queue']),
        ),
  ];
}

Future<List<FoundPrinter>> _networkPrinters() async {
  final own = await _ownAddresses();
  final hosts = [
    for (final prefix in {for (final address in own) _prefix(address)})
      for (var last = 1; last < 255; last++)
        if (!own.contains('$prefix$last')) '$prefix$last',
  ];
  final found = <FoundPrinter>[];
  // Batches keep a whole /24 under three seconds without opening hundreds of sockets at once.
  for (var start = 0; start < hosts.length; start += 64) {
    final answers = await Future.wait(hosts.skip(start).take(64).map(_answers));
    found.addAll([for (final host in answers) if (host != null) FoundPrinter.network(host)]);
  }
  return found;
}

Future<String?> _answers(String host, {Duration timeout = const Duration(milliseconds: 600)}) async {
  try {
    final socket = await Socket.connect(host, _rawPort, timeout: timeout);
    socket.destroy();
    return host;
  } on SocketException {
    return null;
  }
}

Future<List<String>> _ownAddresses() async => [
      for (final nic in await NetworkInterface.list(type: InternetAddressType.IPv4))
        for (final address in nic.addresses)
          if (!address.isLoopback && !address.address.startsWith('169.254.')) address.address,
    ];

String _prefix(String address) => address.substring(0, address.lastIndexOf('.') + 1);

Future<String> installUsbQueue(FoundPrinter printer) async {
  final existing = printer.queue;
  if (existing != null) return existing;
  final name = 'iCodet ${printer.name}';
  String quoted(String value) => "'${value.replaceAll("'", "''")}'";
  // Windows' own pass-through driver: the till sends ready ESC/POS, so no vendor driver is needed.
  final script = '''
\$ErrorActionPreference = 'Stop'
if (-not (Get-PrinterDriver -Name ${quoted(_genericDriver)} -ErrorAction SilentlyContinue)) { Add-PrinterDriver -Name ${quoted(_genericDriver)} }
if (-not (Get-Printer -Name ${quoted(name)} -ErrorAction SilentlyContinue)) { Add-Printer -Name ${quoted(name)} -DriverName ${quoted(_genericDriver)} -PortName ${quoted(printer.usbPort!)} }
'ok'
''';
  final output = await _powershell(script);
  if (output != 'ok') {
    throw const PrinterException('تعذّر تجهيز الطابعة على ويندوز. شغّل البرنامج كمسؤول مرة واحدة أو ثبّت تعريف الطابعة.');
  }
  return name;
}

Future<String> moveToLocalNetwork(String queue) async {
  final own = await _ownAddresses();
  if (own.isEmpty) throw const PrinterException('هذا الجهاز غير متصل بشبكة.');
  final address = await _freeAddress(_prefix(own.first), own);
  if (address == null) throw const PrinterException('لا يوجد عنوان متاح على الشبكة للطابعة.');
  final octets = address.split('.').map(int.parse);
  // Xprinter's set-address command; other brands ignore it, which the check below reports.
  final command = Uint8List.fromList([0x1F, 0x1B, 0x1F, 0x91, 0x00, 0x49, 0x50, ...octets]);
  final failure = await sendRawToWindowsPrinter(queue, command);
  if (failure != null) throw PrinterException(failure);
  for (var attempt = 0; attempt < 10; attempt++) {
    if (await _answers(address, timeout: const Duration(seconds: 1)) != null) return address;
    await Future<void>.delayed(const Duration(seconds: 2));
  }
  throw const PrinterException('لم تظهر الطابعة على الشبكة. هذه الخطوة تعمل مع طابعات Xprinter؛ لغيرها غيّر العنوان من أداة الشركة المصنّعة.');
}

Future<String?> _freeAddress(String prefix, List<String> own) async {
  for (var last = 200; last < 250; last++) {
    final candidate = '$prefix$last';
    if (own.contains(candidate)) continue;
    final ping = await Process.run('ping', ['-n', '1', '-w', '400', candidate]);
    if (!'${ping.stdout}'.contains('TTL=')) return candidate;
  }
  return null;
}

Future<String?> _powershell(String script) async {
  try {
    final result = await Process.run(
      'powershell.exe',
      ['-NoProfile', '-NonInteractive', '-Command', script],
    ).timeout(const Duration(seconds: 30));
    if (result.exitCode != 0) return null;
    return '${result.stdout}'.trim();
  } on ProcessException {
    return null;
  } on TimeoutException {
    return null;
  }
}

// SUMMARY
// Finds printers for the setup wizard: USB printers plugged into this PC with their Windows queue,
// and network printers answering on port 9100 across this PC's local networks. It also gives a
// driverless USB printer a pass-through Windows queue, and moves an Xprinter that sits on another
// network onto a free address of this one over USB, then confirms it answers there.
