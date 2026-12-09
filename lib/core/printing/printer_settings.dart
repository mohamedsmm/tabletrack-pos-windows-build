import 'dart:convert';

import '../storage/secure_store.dart';
import 'escpos.dart';
import 'receipt.dart';

/// How a receipt reaches the paper.
enum PrintMode {
  /// Rendered in the app and sent as dots: identical on every printer.
  raster('صورة'),

  /// Sent as text with a code page, so the printer's own font draws it.
  text('نص'),

  // Ordinary office printers (inkjet, laser) ignore ESC/POS, so the picture goes through their Windows driver.
  driver('تعريف ويندوز');

  const PrintMode(this.label);
  final String label;
}

/// Everything the printer needs to know, as the cashier set it up.
///
/// Paper width is a real setting: it decides how many columns a line holds, so
/// the same receipt is laid out again for 58mm and for 80mm paper.
class PrinterSettings {
  const PrinterSettings({
    this.name = '',
    this.connection = PrinterConnection.network,
    this.host = '',
    this.port = 9100,
    this.queueName = '',
    this.filePath = '',
    this.paper = PaperWidth.mm80,
    this.codePage = EscPosCodePage.cp1256,
    this.mode = PrintMode.raster,
    this.enabled = true,
    this.copies = 1,
  });

  final String name;
  final PrinterConnection connection;
  final String host;
  final int port;
  final String queueName;
  final String filePath;
  final PaperWidth paper;
  final EscPosCodePage codePage;
  final PrintMode mode;
  final bool enabled;
  final int copies;

  bool get isConfigured => switch (connection) {
    PrinterConnection.network => host.isNotEmpty,
    PrinterConnection.usb => queueName.isNotEmpty,
    PrinterConnection.file => filePath.isNotEmpty,
  };

  /// One line the cashier can read back in the settings screen.
  String get summary {
    final parts = <String>[
      paper == PaperWidth.mm58 ? '58mm' : '80mm',
      connection.label,
      if (connection == PrinterConnection.network && host.isNotEmpty)
        '$host:$port',
      if (connection == PrinterConnection.usb && queueName.isNotEmpty)
        queueName,
    ];
    return parts.join(' · ');
  }

  PrinterSettings copyWith({
    String? name,
    PrinterConnection? connection,
    String? host,
    int? port,
    String? queueName,
    String? filePath,
    PaperWidth? paper,
    EscPosCodePage? codePage,
    PrintMode? mode,
    bool? enabled,
    int? copies,
  }) => PrinterSettings(
    name: name ?? this.name,
    connection: connection ?? this.connection,
    host: host ?? this.host,
    port: port ?? this.port,
    queueName: queueName ?? this.queueName,
    filePath: filePath ?? this.filePath,
    paper: paper ?? this.paper,
    codePage: codePage ?? this.codePage,
    mode: mode ?? this.mode,
    enabled: enabled ?? this.enabled,
    copies: copies ?? this.copies,
  );

  PrinterTarget toTarget() => PrinterTarget(
    name: name.isEmpty ? 'طابعة' : name,
    connection: connection,
    host: host.isEmpty ? null : host,
    port: port,
    queueName: queueName.isEmpty ? null : queueName,
    filePath: filePath.isEmpty ? null : filePath,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'connection': connection.name,
    'host': host,
    'port': port,
    'queueName': queueName,
    'filePath': filePath,
    'paper': paper.name,
    'codePage': codePage.name,
    'mode': mode.name,
    'enabled': enabled,
    'copies': copies,
  };

  factory PrinterSettings.fromJson(Map<String, dynamic> json) =>
      PrinterSettings(
        name: json['name']?.toString() ?? '',
        connection: PrinterConnection.values.firstWhere(
          (value) => value.name == json['connection'],
          orElse: () => PrinterConnection.network,
        ),
        host: json['host']?.toString() ?? '',
        port: (json['port'] as num?)?.toInt() ?? 9100,
        queueName: json['queueName']?.toString() ?? '',
        filePath: json['filePath']?.toString() ?? '',
        paper: PaperWidth.values.firstWhere(
          (value) => value.name == json['paper'],
          orElse: () => PaperWidth.mm80,
        ),
        codePage: EscPosCodePage.values.firstWhere(
          (value) => value.name == json['codePage'],
          orElse: () => EscPosCodePage.cp1256,
        ),
        mode: PrintMode.values.firstWhere(
          (value) => value.name == json['mode'],
          orElse: () => PrintMode.raster,
        ),
        enabled: json['enabled'] as bool? ?? true,
        copies: (json['copies'] as num?)?.toInt() ?? 1,
      );
}

/// Persists the printer setup on the device, so a restart keeps the same paper
/// width, connection and queue.
class PrinterSettingsStore {
  // The cashier's own receipt printer keeps the original key; a dashboard printer is linked under its id.
  PrinterSettingsStore(this._store, [int? dashboardPrinterId])
    : _key = dashboardPrinterId == null ? 'pos.printer' : 'pos.printer.$dashboardPrinterId';

  final SecureStore _store;
  final String _key;

  Future<PrinterSettings> load() async {
    final raw = await _store.read(_key);
    if (raw == null || raw.isEmpty) return const PrinterSettings();
    try {
      return PrinterSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const PrinterSettings();
    }
  }

  Future<bool> exists() async => ((await _store.read(_key)) ?? '').isNotEmpty;

  Future<void> save(PrinterSettings settings) =>
      _store.write(_key, jsonEncode(settings.toJson()));
}
