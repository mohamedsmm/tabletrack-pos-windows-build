import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/database.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/json.dart';
import '../domain/receipt_options.dart';

class LocalReceiptSettings {
  LocalReceiptSettings(this._db, this._api, {this.branchId = 0}) : _cache = KvCache(_db);

  final PosDatabase _db;
  final ApiClient _api;
  final KvCache _cache;
  final int branchId;

  // Per branch: a till that switches branch must never print the other branch's header.
  String get _settingsKey => 'receipt_settings_$branchId';
  String get _versionKey => 'receipt_settings_version_$branchId';
  static const _logoKey = 'receipt_logo';
  static const _paymentQrKey = 'receipt_payment_qr';
  static const _uuid = Uuid();

  Future<ReceiptSettingsRow?> _row() =>
      (_db.select(_db.receiptSettingsRows)..where((t) => t.branchId.equals(branchId))).getSingleOrNull();

  Future<ReceiptOptions> _saved() async => ReceiptOptions(asMap(await _cache.read(_settingsKey)));

  /// What a sale prints: the copy on the device, so printing never waits on the network.
  Future<ReceiptOptions> forPrinting() async {
    final saved = await _saved();
    return saved.json.isEmpty ? load() : saved;
  }

  /// One tiny read per sync tick: the whole settings reload only when the server's version moved.
  Future<void> refreshIfStale() async {
    final known = asInt(await _cache.read(_versionKey));
    try {
      final reply = asMap(await _api.get('/platform/receipt-settings/version'));
      final remote = asInt(reply['version']);
      if (remote == null || remote == known) return;
      await load();
    } on ApiException {
      // Offline or refused: the device copy keeps printing, as it always has.
      return;
    }
  }

  Future<ReceiptOptions> load() async {
    // An unsent edit on the device wins until it reaches the server.
    if ((await _row())?.pendingSync == true) return _saved();
    try {
      final remote = ReceiptOptions(asMap(await _api.get('/platform/receipt-settings')));
      await _cache.write(_settingsKey, remote.json);
      await _cache.write(_versionKey, asInt(remote.json['version']));
      await _mark(pending: false);
      await _keepImage(_logoKey, remote.logoUrl);
      await _keepImage(_paymentQrKey, remote.paymentQrUrl);
      return remote;
    } on ApiException {
      return _saved();
    }
  }

  Future<Uint8List?> logo() => _image(_logoKey);

  Future<Uint8List?> paymentQr() => _image(_paymentQrKey);

  Future<Uint8List?> _image(String key) async {
    final saved = asString(await _cache.read(key));
    if (saved == null) return null;
    return base64Decode(saved.substring(saved.indexOf('|') + 1));
  }

  // A picture is stored with its address, so it is downloaded again only when the dashboard changes it.
  Future<void> _keepImage(String key, String? url) async {
    if (url == null) return _cache.write(key, null);
    final saved = asString(await _cache.read(key)) ?? '';
    if (saved.startsWith('$url|')) return;
    try {
      final response = await Dio().get<List<int>>(url, options: Options(responseType: ResponseType.bytes));
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) return;
      await _cache.write(key, '$url|${base64Encode(bytes)}');
    } on DioException {
      return;
    }
  }

  Future<void> _mark({required bool pending}) => _db.into(_db.receiptSettingsRows).insertOnConflictUpdate(
        ReceiptSettingsRowsCompanion.insert(
          branchId: Value(branchId),
          pendingSync: Value(pending),
          lastError: const Value(null),
          updatedAt: DateTime.now(),
        ),
      );

  /// Saves on the device first and queues the upload, so an edit made offline is printed at once.
  Future<ReceiptOptions> save(ReceiptOptions next) async {
    await _cache.write(_settingsKey, next.json);
    await _mark(pending: true);
    await _db.into(_db.outboxEntries).insert(
          OutboxEntriesCompanion.insert(
            uuid: _uuid.v4(),
            kind: 'receipt_settings',
            payload: jsonEncode(next.toServer()),
            createdAt: DateTime.now(),
          ),
        );
    return next;
  }

  Future<int> pendingCount() async => (await _row())?.pendingSync == true ? 1 : 0;

  Future<String?> lastError() async => (await _row())?.lastError;
}

// SUMMARY
// The receipt settings on this device: read from the server when it answers and kept for offline,
// with the restaurant logo and payment QR stored beside them; an edit is saved on the device at once and queued
// for upload, and wins over the server's copy until it is sent.
